import { del, get, set } from 'idb-keyval';
import type { Engine } from '../engine/types';
import type { FileStore } from '../files/types';
import { decodePayload, encodePayload } from './codec';
import { collectProject } from './collect';
import { applyProject } from './open';

/** An entry of the saved projects' index. */
export interface SavedProject {
  id: string;
  name: string;
  /** Milliseconds since the epoch. */
  created: number;
  modified: number;
  /** Bytes of the compressed payload. */
  size: number;
}

const indexKey = 'traceability.projects';
const payloadKey = (id: string) => `traceability.project.${id}`;

const listeners = new Set<() => void>();
let index: readonly SavedProject[] = read();

function read(): SavedProject[] {
  try {
    const stored = JSON.parse(localStorage.getItem(indexKey) ?? '[]') as unknown;
    return Array.isArray(stored) ? stored.filter((p): p is SavedProject => typeof p?.id === 'string') : [];
  } catch {
    return [];
  }
}

function write(next: SavedProject[]) {
  index = [...next].sort((a, b) => b.modified - a.modified);
  localStorage.setItem(indexKey, JSON.stringify(index));
  for (const listener of listeners) listener();
}

// Another tab saving a project updates this one's list.
window.addEventListener('storage', (event) => {
  if (event.key !== indexKey) return;
  index = read();
  for (const listener of listeners) listener();
});

/**
 * Projects saved in this browser. The index (names, dates, sizes) is small
 * and lives in localStorage; each project is its share payload (a Brotli
 * `Project` buffer in base64url, so a saved project opens like a share link)
 * kept in IndexedDB, because localStorage holds only about 5 MB per site.
 */
export const projectLibrary = {
  /** Saved projects, most recently modified first. A stable array between changes. */
  list: (): readonly SavedProject[] => index,
  subscribe(listener: () => void) {
    listeners.add(listener);
    return () => {
      listeners.delete(listener);
    };
  },

  /** Saves the current work as `name`, over the project `id` when given; returns the saved entry. */
  async save(engine: Engine, store: FileStore, name: string, id?: string): Promise<SavedProject> {
    const project = await collectProject(engine, store, { files: true, annotations: true });
    const { payload } = await encodePayload(project);
    const now = Date.now();
    const previous = id ? index.find((p) => p.id === id) : undefined;
    const entry: SavedProject = {
      id: previous?.id ?? crypto.randomUUID(),
      name: name.trim() || 'Untitled',
      created: previous?.created ?? now,
      modified: now,
      size: payload.length,
    };
    await set(payloadKey(entry.id), payload);
    write([...index.filter((p) => p.id !== entry.id), entry]);
    return entry;
  },

  /** Replaces the current work with the saved project `id`. */
  async open(engine: Engine, store: FileStore, id: string): Promise<SavedProject> {
    const entry = index.find((p) => p.id === id);
    const payload = await get<string>(payloadKey(id));
    if (!entry || !payload) throw new Error('This project is no longer stored in the browser.');
    await applyProject(engine, store, await decodePayload(payload));
    return entry;
  },

  /** Renames the saved project `id`; a blank name is ignored. */
  rename(id: string, name: string) {
    const trimmed = name.trim();
    if (!trimmed) return;
    write(index.map((p) => (p.id === id ? { ...p, name: trimmed } : p)));
  },

  /** Deletes the saved project `id`. */
  async remove(id: string) {
    write(index.filter((p) => p.id !== id));
    await del(payloadKey(id));
  },
};
