import { useSyncExternalStore } from 'react';
import { StoredText } from '../shell/storage';

/**
 * Whether typeset LaTeX is set in OpenDyslexic instead of Computer Modern.
 * index.html reads the same key before the first paint (a test checks it).
 */
export const dyslexicFontKey = 'traceability.dyslexic-font';

/** The class on `<html>` that switches the typeset text font (styles/dyslexia.css). */
export const dyslexicFontClass = 'font-dyslexic';

const stored = new StoredText(dyslexicFontKey, 'off');

/** Loads the font and its overrides once; only users who turn the option on download them. */
let styles: Promise<unknown> | null = null;
function loadStyles(): Promise<unknown> {
  styles ??= import('../styles/dyslexia.css');
  return styles;
}

function apply() {
  const on = getDyslexicFont();
  if (on) void loadStyles();
  document.documentElement.classList.toggle(dyslexicFontClass, on);
}

/** Whether the dyslexia-friendly font is on. */
export function getDyslexicFont(): boolean {
  return stored.get() === 'on';
}

/** Turns the dyslexia-friendly font on or off and remembers the choice. */
export function setDyslexicFont(on: boolean) {
  stored.set(on ? 'on' : 'off');
}

stored.subscribe(apply);
apply();

/** `getDyslexicFont` as a hook. */
export function useDyslexicFont(): boolean {
  return useSyncExternalStore(stored.subscribe, getDyslexicFont);
}
