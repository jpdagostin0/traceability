import { useSyncExternalStore } from 'react';
import { createFileStore } from './store';
import type { FileEntry } from './types';

export { guessType, normalizePath } from './store';
export type { FileEntry, FileStore, ProjectFile } from './types';

/** The project's files, shared by the Files panel, the engine and the typesetter. */
export const fileStore = createFileStore();

/** Every project file, sorted by path; re-renders on each change. */
export function useFiles(): readonly FileEntry[] {
  return useSyncExternalStore(fileStore.subscribe, fileStore.list);
}

/** Total size of `files` in bytes. */
export function totalSize(files: readonly FileEntry[]): number {
  return files.reduce((n, f) => n + f.size, 0);
}
