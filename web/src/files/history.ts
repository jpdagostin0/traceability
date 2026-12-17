// Revisions of the project's files and of the two editor documents, in an
// IndexedDB database of their own (`traceability-history`) through
// idb-keyval: `index:<doc>` holds a document's revision list, `data:<id>` the
// bytes of one revision. Revisions are never pruned.
import { createStore, del, get, set, setMany } from 'idb-keyval';
import { serial } from './serial';

/** Files above this many bytes (4 MB, as the UI counts) keep no history. */
export const historyLimit = 4_000_000;

/** A document with a history: `editor:main.tex`, `editor:main.lua` or `file:<path>`. */
export type HistoryKey = `editor:${'main.tex' | 'main.lua'}` | `file:${string}`;

/** The history key of the project file at `path`. */
export const fileKey = (path: string): HistoryKey => `file:${path}`;

/** The name the history view shows for `key`. */
export const historyName = (key: HistoryKey) => key.slice(key.indexOf(':') + 1);

/** One stored version of a document. */
export interface Revision {
  id: string;
  /** Milliseconds since the epoch. */
  time: number;
  size: number;
}

/** What `fileHistory.record` did with the data. */
export type RecordResult = 'recorded' | 'unchanged' | 'too-large';

const db = createStore('traceability-history', 'revisions');
const indexKey = (key: HistoryKey) => `index:${key}`;
const dataKey = (id: string) => `data:${id}`;

const listeners = new Set<(key: HistoryKey) => void>();
// One operation at a time, so an index read-modify-write never interleaves.
const run = serial();

const changed = (key: HistoryKey) => {
  for (const listener of listeners) listener(key);
};

const sameBytes = (a: Uint8Array, b: Uint8Array) => a.length === b.length && a.every((byte, i) => byte === b[i]);

async function index(key: HistoryKey): Promise<Revision[]> {
  return (await get<Revision[]>(indexKey(key), db)) ?? [];
}

/** The revision store; operations run one at a time. */
export const fileHistory = {
  /** Revisions of `key`, oldest first. */
  list: (key: HistoryKey) => run(() => index(key)),

  /** The bytes of revision `id`; empty when it is gone. */
  read: (id: string) => run(async () => (await get<Uint8Array>(dataKey(id), db)) ?? new Uint8Array()),

  /** Adds `data` as the newest revision unless it equals the newest one or is too large. */
  record: (key: HistoryKey, data: Uint8Array) =>
    run(async (): Promise<RecordResult> => {
      if (data.byteLength > historyLimit) return 'too-large';
      const revisions = await index(key);
      const last = revisions.at(-1);
      if (last && last.size === data.byteLength) {
        const previous = await get<Uint8Array>(dataKey(last.id), db);
        if (previous && sameBytes(previous, data)) return 'unchanged';
      }
      const revision: Revision = { id: crypto.randomUUID(), time: Date.now(), size: data.byteLength };
      await set(dataKey(revision.id), data.slice(), db);
      await set(indexKey(key), [...revisions, revision], db);
      changed(key);
      return 'recorded';
    }),

  /** Carries the history of a renamed file over to its new path. */
  move: (from: HistoryKey, to: HistoryKey) =>
    run(async () => {
      if (from === to) return;
      const [moving, existing] = await Promise.all([index(from), index(to)]);
      if (!moving.length) return;
      await setMany([[indexKey(to), [...moving, ...existing].sort((a, b) => a.time - b.time)]], db);
      await del(indexKey(from), db);
      changed(from);
      changed(to);
    }),

  /** Calls `listener` with the key of every document whose history changed. */
  subscribe(listener: (key: HistoryKey) => void) {
    listeners.add(listener);
    return () => {
      listeners.delete(listener);
    };
  },
};
