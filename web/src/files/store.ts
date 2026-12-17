import { configureSingle, fs } from '@zenfs/core';
import { IndexedDB } from '@zenfs/dom';
import mime from 'mime/lite';
import type { FileEntry, FileStore, ProjectFile } from './types';

/** IndexedDB database the project files live in. */
const STORE_NAME = 'traceability-files';

interface Stored {
  entry: FileEntry;
  data: Uint8Array;
}

/** `./a//b` -> `a/b`. Throws for `..` and for an empty path. */
export function normalizePath(path: string): string {
  const parts = path.split(/[/\\]+/).filter((part) => part && part !== '.');
  if (parts.includes('..')) throw new Error(`'..' is not allowed in file paths: '${path}'`);
  if (!parts.length) throw new Error('empty file path');
  return parts.join('/');
}

/** The MIME type of `path` from its extension, or `fallback`. */
export function guessType(path: string, fallback = ''): string {
  const ext = path.slice(path.lastIndexOf('.') + 1).toLowerCase();
  // `mime` has no entries for these, and they are text the editors can open.
  const extra: Record<string, string> = { lua: 'text/x-lua', tex: 'text/x-tex', csv: 'text/csv' };
  return extra[ext] ?? mime.getType(path) ?? (fallback || 'application/octet-stream');
}

/**
 * A `FileStore` on ZenFS with the IndexedDB backend. Every file is also kept
 * in memory, so `list`, `url` and `snapshot` need no disk access.
 */
export function createFileStore(): FileStore {
  const files = new Map<string, Stored>();
  const urls = new Map<string, string>();
  const listeners = new Set<() => void>();
  let entries: readonly FileEntry[] = [];
  // Operations run one after another so the index matches the disk.
  let queue: Promise<unknown> = Promise.resolve();

  const run = <T>(op: () => Promise<T>): Promise<T> => {
    const next = queue.then(op);
    queue = next.catch(() => {});
    return next;
  };

  const changed = () => {
    entries = [...files.values()].map((f) => f.entry).sort((a, b) => (a.path < b.path ? -1 : a.path > b.path ? 1 : 0));
    for (const listener of listeners) listener();
  };

  const revoke = (path: string) => {
    const url = urls.get(path);
    if (url) URL.revokeObjectURL(url);
    urls.delete(path);
  };

  const parentDir = (path: string) => path.slice(0, path.lastIndexOf('/') + 1);

  async function writeDisk(path: string, data: Uint8Array) {
    const dir = parentDir(path);
    if (dir) await fs.promises.mkdir(`/${dir}`, { recursive: true });
    await fs.promises.writeFile(`/${path}`, data);
  }

  async function walk(dir: string, out: string[]) {
    for (const entry of await fs.promises.readdir(dir || '/', { withFileTypes: true })) {
      const path = dir ? `${dir}/${entry.name}` : entry.name;
      if (entry.isDirectory()) await walk(path, out);
      else if (entry.isFile()) out.push(path);
    }
  }

  function put(path: string, data: Uint8Array, type: string | undefined, modified: number) {
    revoke(path);
    files.set(path, { entry: { path, size: data.byteLength, type: guessType(path, type), modified }, data });
  }

  const ready = (async () => {
    await configureSingle({ backend: IndexedDB, storeName: STORE_NAME });
    const paths: string[] = [];
    await walk('', paths);
    for (const path of paths) {
      const [data, stat] = await Promise.all([fs.promises.readFile(`/${path}`), fs.promises.stat(`/${path}`)]);
      put(path, new Uint8Array(data), undefined, stat.mtimeMs);
    }
    changed();
  })();

  const after = <T>(op: () => Promise<T>) => run(async () => {
    await ready;
    return op();
  });

  return {
    ready,
    list: () => entries,
    subscribe(listener) {
      listeners.add(listener);
      return () => listeners.delete(listener);
    },
    async read(path) {
      await ready;
      const file = files.get(normalizePath(path));
      if (!file) throw new Error(`no file '${path}'`);
      return file.data;
    },
    write: (path, data, type) =>
      after(async () => {
        const target = normalizePath(path);
        await writeDisk(target, data);
        put(target, data.slice(), type, Date.now());
        changed();
      }),
    remove: (path) =>
      after(async () => {
        const target = normalizePath(path);
        if (!files.has(target)) return;
        await fs.promises.rm(`/${target}`);
        revoke(target);
        files.delete(target);
        changed();
      }),
    rename: (from, to) =>
      after(async () => {
        const source = normalizePath(from);
        const target = normalizePath(to);
        const file = files.get(source);
        if (!file) throw new Error(`no file '${from}'`);
        if (source === target) return;
        if (files.has(target)) throw new Error(`'${target}' already exists`);
        const dir = parentDir(target);
        if (dir) await fs.promises.mkdir(`/${dir}`, { recursive: true });
        await fs.promises.rename(`/${source}`, `/${target}`);
        revoke(source);
        files.delete(source);
        put(target, file.data, file.entry.type, Date.now());
        changed();
      }),
    snapshot: async () => {
      await ready;
      return entries.map((e) => ({ path: e.path, data: files.get(e.path)!.data }));
    },
    replaceAll: (next: ProjectFile[]) =>
      after(async () => {
        for (const entry of await fs.promises.readdir('/')) {
          await fs.promises.rm(`/${entry}`, { recursive: true, force: true });
        }
        for (const path of [...files.keys()]) revoke(path);
        files.clear();
        for (const file of next) {
          const path = normalizePath(file.path);
          await writeDisk(path, file.data);
          put(path, file.data, undefined, Date.now());
        }
        changed();
      }),
    url(path) {
      let target: string;
      try {
        target = normalizePath(path);
      } catch {
        return null;
      }
      const file = files.get(target);
      if (!file) return null;
      let url = urls.get(target);
      if (!url) {
        url = URL.createObjectURL(new Blob([file.data as BlobPart], { type: file.entry.type }));
        urls.set(target, url);
      }
      return url;
    },
  };
}
