import type { FileEntry, FileStore, ProjectFile } from '../files/types';

const mimeTypes: Record<string, string> = {
  png: 'image/png',
  jpg: 'image/jpeg',
  jpeg: 'image/jpeg',
  gif: 'image/gif',
  svg: 'image/svg+xml',
  webp: 'image/webp',
  csv: 'text/csv',
  json: 'application/json',
  txt: 'text/plain',
  lua: 'text/x-lua',
  tex: 'text/x-tex',
};

function guessType(path: string): string {
  return mimeTypes[path.split('.').pop()?.toLowerCase() ?? ''] ?? 'application/octet-stream';
}

function normalise(path: string): string {
  return path
    .split('/')
    .filter((part) => part !== '' && part !== '.' && part !== '..')
    .join('/');
}

interface MemoryFile {
  entry: FileEntry;
  data: Uint8Array;
  url: string | null;
}

/**
 * A `FileStore` that keeps files in memory only: they are lost on reload. A
 * stand-in until the ZenFS store on IndexedDB is wired up, and a test double.
 */
export function createMemoryFileStore(initial: ProjectFile[] = []): FileStore {
  const files = new Map<string, MemoryFile>();
  const listeners = new Set<() => void>();
  let entries: readonly FileEntry[] = [];

  const changed = () => {
    entries = [...files.values()].map((file) => file.entry).sort((a, b) => a.path.localeCompare(b.path));
    for (const listener of listeners) listener();
  };

  const drop = (path: string) => {
    const file = files.get(path);
    if (file?.url) URL.revokeObjectURL(file.url);
    files.delete(path);
  };

  const put = (path: string, data: Uint8Array, type?: string) => {
    const clean = normalise(path);
    if (!clean) throw new Error(`Invalid file path: ${path}`);
    drop(clean);
    files.set(clean, {
      entry: { path: clean, size: data.length, type: type || guessType(clean), modified: Date.now() },
      data: data.slice(),
      url: null,
    });
  };

  for (const file of initial) put(file.path, file.data);
  changed();

  const missing = (path: string) => new Error(`No such file: ${path}`);

  return {
    ready: Promise.resolve(),
    list: () => entries,
    subscribe(listener) {
      listeners.add(listener);
      return () => listeners.delete(listener);
    },
    async read(path) {
      const file = files.get(normalise(path));
      if (!file) throw missing(path);
      return file.data.slice();
    },
    async write(path, data, type) {
      put(path, data, type);
      changed();
    },
    async remove(path) {
      if (!files.has(normalise(path))) throw missing(path);
      drop(normalise(path));
      changed();
    },
    async rename(from, to) {
      const file = files.get(normalise(from));
      if (!file) throw missing(from);
      drop(normalise(from));
      put(to, file.data, file.entry.type);
      changed();
    },
    async snapshot() {
      return entries.map((entry) => ({ path: entry.path, data: files.get(entry.path)!.data.slice() }));
    },
    async replaceAll(next) {
      for (const path of [...files.keys()]) drop(path);
      for (const file of next) put(file.path, file.data);
      changed();
    },
    url(path) {
      const file = files.get(normalise(path));
      if (!file) return null;
      file.url ??= URL.createObjectURL(new Blob([file.data as Uint8Array<ArrayBuffer>], { type: file.entry.type }));
      return file.url;
    },
  };
}
