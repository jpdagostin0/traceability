import { useCallback, useEffect, useState } from 'react';

/** A string kept in localStorage, falling back to `initial` when nothing is stored. */
export function useStoredText(key: string, initial: string): [string, (value: string) => void] {
  const [value, setValue] = useState(() => {
    try {
      return localStorage.getItem(key) ?? initial;
    } catch {
      return initial;
    }
  });

  useEffect(() => {
    const timer = window.setTimeout(() => {
      try {
        // An unedited text is not stored, so a newer default reaches the user.
        if (value === initial) localStorage.removeItem(key);
        else localStorage.setItem(key, value);
      } catch {
        // Storage may be full or disabled; the text still lives in memory.
      }
    }, 250);
    return () => window.clearTimeout(timer);
  }, [key, value, initial]);

  return [value, useCallback((next: string) => setValue(next), [])];
}
