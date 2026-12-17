import { useSyncExternalStore } from 'react';
import { palettes, type Palette } from './monokai';

export type ColorMode = 'dark' | 'light';

const key = 'sample-pipeline.color-mode';
const listeners = new Set<() => void>();

function initial(): ColorMode {
  const stored = localStorage.getItem(key);
  if (stored === 'dark' || stored === 'light') return stored;
  return matchMedia('(prefers-color-scheme: light)').matches ? 'light' : 'dark';
}

let mode: ColorMode = initial();

function apply() {
  const root = document.documentElement;
  root.dataset.bsTheme = mode;
  for (const [name, value] of Object.entries(palettes[mode])) {
    root.style.setProperty(`--mk-${name.replace(/[A-Z]/g, (c) => `-${c.toLowerCase()}`)}`, value);
  }
}

apply();

export function getColorMode(): ColorMode {
  return mode;
}

export function setColorMode(next: ColorMode) {
  mode = next;
  localStorage.setItem(key, next);
  apply();
  listeners.forEach((listener) => listener());
}

export function subscribeColorMode(listener: () => void): () => void {
  listeners.add(listener);
  return () => listeners.delete(listener);
}

/** The active colour mode; also mirrored on `<html data-bs-theme>` and `--mk-*` CSS variables. */
export function useColorMode(): ColorMode {
  return useSyncExternalStore(subscribeColorMode, getColorMode);
}

export function usePalette(): Palette {
  return palettes[useColorMode()];
}
