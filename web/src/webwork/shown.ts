// The problems on screen, by the `data-pg-shown` id on their section, so the PDF export
// prints the version the reader sees. Light on purpose: the export imports it
// without the PG engine.
import type { Problem } from './problem';

/** A problem as the reader sees it: the seeded version and its exercise label. */
export interface ShownProblem {
  problem: Problem;
  label: string;
}

const shown = new Map<string, ShownProblem>();

/** Records the problem shown under `id` until the returned function is called. */
export function showProblem(id: string, entry: ShownProblem): () => void {
  shown.set(id, entry);
  return () => {
    if (shown.get(id) === entry) shown.delete(id);
  };
}

/** The problem shown under `id`, if it is still on screen. */
export const shownProblem = (id: string): ShownProblem | undefined => shown.get(id);
