import { createContext } from 'react';

/**
 * Where `\pgproblem{name}` finds `problems/<name>.pg` when a page typesets a
 * document other than the project's (a Textbooks chapter); null means the
 * project files.
 */
export interface ProblemSourceValue {
  /** The problem file's text, or null when it is missing. */
  read(path: string): Promise<string | null>;
  /** Put before exercise numbers: the chapter number, as in "Exercise 7.1". */
  numberPrefix: string;
  /** Keeps the seeds of equally named problems in different documents apart. */
  scope: string;
}

export const ProblemSource = createContext<ProblemSourceValue | null>(null);

/** A problem source over files already in memory (a chapter's folder). */
export function problemsIn(files: { path: string; data: Uint8Array }[], numberPrefix: string, scope: string): ProblemSourceValue {
  return {
    read: async (path) => {
      const file = files.find((f) => f.path === path);
      return file ? new TextDecoder().decode(file.data) : null;
    },
    numberPrefix,
    scope,
  };
}
