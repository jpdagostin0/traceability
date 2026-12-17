import { useSyncExternalStore } from 'react';

/** A short message about a menu action, shown in the bottom bar. */
export interface Notice {
  kind: 'info' | 'error';
  text: string;
}

/** How long (ms) a finished notice stays up. */
const lifetime = 6000;

let current: Notice | null = null;
let timer = 0;
const listeners = new Set<() => void>();

/** Shows `notice`; with `sticky` it stays until the next one (progress), else it fades after a while. */
export function showNotice(notice: Notice | null, sticky = false) {
  current = notice;
  window.clearTimeout(timer);
  if (notice && !sticky) timer = window.setTimeout(() => showNotice(null), lifetime);
  for (const listener of listeners) listener();
}

const subscribe = (listener: () => void) => {
  listeners.add(listener);
  return () => {
    listeners.delete(listener);
  };
};

/**
 * Runs a menu action, showing `busy` while it works and its error, if any,
 * afterwards; `done` is shown when it succeeds.
 */
export async function runWithNotice(busy: string, work: () => Promise<unknown>, done?: string) {
  showNotice({ kind: 'info', text: `${busy}…` }, true);
  try {
    await work();
    showNotice(done ? { kind: 'info', text: done } : null);
  } catch (error) {
    showNotice({ kind: 'error', text: `${busy} failed: ${error instanceof Error ? error.message : String(error)}` });
  }
}

/** The notice on show, if any. */
export function useNotice(): Notice | null {
  return useSyncExternalStore(subscribe, () => current);
}
