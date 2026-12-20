// The Textbooks reader's own preferences, kept in localStorage.
import { useSyncExternalStore } from 'react';
import { z } from 'zod';

const schema = z.object({
  /** Pause the scene when it moves past a passage that ends with a question. */
  pauseAtQuestions: z.boolean().catch(false),
});

export type ReaderSettings = z.infer<typeof schema>;

const key = 'traceability.reader.v1';

function load(): ReaderSettings {
  try {
    return schema.parse(JSON.parse(localStorage.getItem(key) ?? '{}'));
  } catch {
    return schema.parse({});
  }
}

let current: ReaderSettings | null = null;
const listeners = new Set<() => void>();

export const readerSettings = {
  get(): ReaderSettings {
    current ??= load();
    return current;
  },
  set(patch: Partial<ReaderSettings>) {
    current = schema.parse({ ...readerSettings.get(), ...patch });
    try {
      localStorage.setItem(key, JSON.stringify(current));
    } catch {
      // Storage may be full or disabled; the setting still holds for this page.
    }
    listeners.forEach((listener) => listener());
  },
  subscribe(listener: () => void) {
    listeners.add(listener);
    return () => {
      listeners.delete(listener);
    };
  },
};

export function useReaderSettings(): ReaderSettings {
  return useSyncExternalStore(readerSettings.subscribe, readerSettings.get, readerSettings.get);
}
