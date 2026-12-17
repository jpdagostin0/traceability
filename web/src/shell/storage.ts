import { useSyncExternalStore } from 'react';

/** A string kept in localStorage, falling back to `initial` when nothing is stored. */
export class StoredText {
  private value: string;
  private readonly listeners = new Set<() => void>();

  constructor(
    readonly key: string,
    readonly initial: string,
  ) {
    this.value = this.load();
  }

  private load(): string {
    try {
      return localStorage.getItem(this.key) ?? this.initial;
    } catch {
      return this.initial;
    }
  }

  get = (): string => this.value;

  /** Replaces the text; written right away, so nothing is lost when the page closes after an edit. */
  set = (value: string) => {
    if (value === this.value) return;
    this.value = value;
    try {
      // An unedited text is not stored, so a newer default reaches the user.
      if (value === this.initial) localStorage.removeItem(this.key);
      else localStorage.setItem(this.key, value);
    } catch {
      // Storage may be full or disabled; the text still lives in memory.
    }
    for (const listener of this.listeners) listener();
  };

  subscribe = (listener: () => void) => {
    this.listeners.add(listener);
    return () => {
      this.listeners.delete(listener);
    };
  };
}

/** The current text of `store` and its setter. */
export function useStoredText(store: StoredText): [string, (value: string) => void] {
  return [useSyncExternalStore(store.subscribe, store.get), store.set];
}
