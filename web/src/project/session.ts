import { useSyncExternalStore } from 'react';
import type { Engine } from '../engine/types';
import type { FileStore } from '../files/types';
import { editorText } from '../shell/editorText';

/** The saved project the work belongs to, if any, and whether it changed since it was saved or opened. */
export interface ProjectSession {
  id: string | null;
  name: string | null;
  dirty: boolean;
}

const key = 'traceability.current-project';
const listeners = new Set<() => void>();
let session: ProjectSession = load();
/** Set while a project replaces the work, so its own changes do not count as edits. */
let replacing = 0;
let tracking = false;
/** Annotation and file listeners may fire this long (ms) after a replacement settles. */
const settleTime = 300;

function load(): ProjectSession {
  try {
    const stored = JSON.parse(localStorage.getItem(key) ?? 'null') as ProjectSession | null;
    if (stored && typeof stored.dirty === 'boolean') return stored;
  } catch {
    // Fall through to an untitled session.
  }
  return { id: null, name: null, dirty: false };
}

function update(next: ProjectSession) {
  if (next.id === session.id && next.name === session.name && next.dirty === session.dirty) return;
  session = next;
  try {
    localStorage.setItem(key, JSON.stringify(session));
  } catch {
    // The session then lasts for this page only.
  }
  for (const listener of listeners) listener();
}

const edited = () => {
  if (!replacing && !session.dirty) update({ ...session, dirty: true });
};

/** The current `ProjectSession`, persisted in localStorage. */
export const projectSession = {
  get: () => session,
  subscribe(listener: () => void) {
    listeners.add(listener);
    return () => {
      listeners.delete(listener);
    };
  },

  /** Starts counting edits to the texts, the files and the annotations; once per page. */
  track(engine: Engine, store: FileStore) {
    if (tracking) return;
    tracking = true;
    editorText.latex.subscribe(edited);
    editorText.lua.subscribe(edited);
    engine.subscribeAnnotations(edited);
    // Mounting the file system lists the stored files, which is no edit.
    void store.ready.then(() => store.subscribe(edited));
  },

  /** Runs `work`, which replaces the whole project, without marking it edited. */
  async replacing<T>(work: () => Promise<T>): Promise<T> {
    replacing++;
    try {
      return await work();
    } finally {
      window.setTimeout(() => replacing--, settleTime);
    }
  },

  /** The work now matches the saved project `id` (or nothing saved, for null). */
  saved(id: string | null, name: string | null) {
    update({ id, name, dirty: false });
  },

  /** The saved project `id` was renamed to `name`. */
  rename(id: string, name: string) {
    if (session.id === id) update({ ...session, name });
  },

  /** The saved project `id` was deleted; the work stays but no longer belongs to it. */
  forget(id: string) {
    if (session.id === id) this.detach();
  },

  /** The work no longer belongs to a saved project, for example after a share link replaced it. */
  detach() {
    update({ id: null, name: null, dirty: true });
  },
};

/** The current project session; re-renders on each change. */
export function useProjectSession(): ProjectSession {
  return useSyncExternalStore(projectSession.subscribe, projectSession.get);
}
