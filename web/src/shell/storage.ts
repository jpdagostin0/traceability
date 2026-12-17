import { useEffect, useState } from 'react';

/** A string kept in localStorage, falling back to `initial` when nothing is stored. */
export function useStoredText(key: string, initial: string): [string, (value: string) => void] {
  const [value, setValue] = useState(() => {
    try {
      return localStorage.getItem(key) ?? initial;
    } catch {
      return initial;
    }
  });

  // Written on every change, so nothing is lost when the page closes right after an edit.
  useEffect(() => {
    try {
      // An unedited text is not stored, so a newer default reaches the user.
      if (value === initial) localStorage.removeItem(key);
      else localStorage.setItem(key, value);
    } catch {
      // Storage may be full or disabled; the text still lives in memory.
    }
  }, [key, value, initial]);

  return [value, setValue];
}
