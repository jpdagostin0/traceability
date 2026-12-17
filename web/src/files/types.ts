// The project's uploaded files: what the Files panel shows, what scripts read
// through `require` and `pipeline.fs`, and what share links carry.
import type { ProjectFile } from '../engine/types';

export type { ProjectFile };

/** One project file as listed, without its contents. */
export interface FileEntry {
  /** Relative, `/`-separated, no leading slash. */
  path: string;
  size: number;
  /** MIME type, guessed from the extension when the browser gives none. */
  type: string;
  /** Milliseconds since the epoch. */
  modified: number;
}

/**
 * The files of the project, kept in a ZenFS file system backed by IndexedDB,
 * so they survive reloads. Paths are normalised: no leading slash, no `..`.
 */
export interface FileStore {
  /** Resolves once the file system is mounted and `list()` is filled. */
  readonly ready: Promise<void>;
  /** Every file, sorted by path. A stable array between changes. */
  list(): readonly FileEntry[];
  /** Calls `listener` after every change. */
  subscribe(listener: () => void): () => void;
  /** The file's bytes; rejects when there is no such file. */
  read(path: string): Promise<Uint8Array>;
  /** Creates or replaces a file; missing folders are created. */
  write(path: string, data: Uint8Array, type?: string): Promise<void>;
  /** Deletes a file; a no-op when it is missing. */
  remove(path: string): Promise<void>;
  /** Moves a file; rejects when the source is missing or the target exists. */
  rename(from: string, to: string): Promise<void>;
  /** Every file with its contents. */
  snapshot(): Promise<ProjectFile[]>;
  /** Removes every file and writes `files` instead. */
  replaceAll(files: ProjectFile[]): Promise<void>;
  /** An object URL for the file, for previews and `\includegraphics`; null when missing. */
  url(path: string): string | null;
}
