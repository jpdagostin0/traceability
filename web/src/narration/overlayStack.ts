/**
 * The mounted narration overlays, newest last. The playground stays mounted
 * (hidden) while a reader page shows its own render over the same engine, so
 * two overlays can exist; only the newest shows its transcript and
 * subtitle, or the page would hold the transcript twice.
 */
export function createOverlayStack() {
  let stack: readonly symbol[] = [];
  const listeners = new Set<() => void>();
  const emit = () => listeners.forEach((listener) => listener());
  return {
    /** Adds an overlay on top; returns the function that removes it. */
    push(id: symbol): () => void {
      stack = [...stack.filter((s) => s !== id), id];
      emit();
      return () => {
        stack = stack.filter((s) => s !== id);
        emit();
      };
    },
    /** The overlay that shows, or null when none is mounted. */
    top: (): symbol | null => stack[stack.length - 1] ?? null,
    subscribe(listener: () => void): () => void {
      listeners.add(listener);
      return () => listeners.delete(listener);
    },
  };
}

/** The page's overlays. */
export const overlayStack = createOverlayStack();
