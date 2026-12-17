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

/** `#rrggbb` as the `r, g, b` triplet Bootstrap's `*-rgb` variables expect. */
function triplet(hex: string): string {
  const value = Number.parseInt(hex.slice(1), 16);
  return `${value >> 16}, ${(value >> 8) & 0xff}, ${value & 0xff}`;
}

function apply() {
  const root = document.documentElement;
  root.dataset.bsTheme = mode;
  for (const [name, value] of Object.entries(palettes[mode])) {
    const variable = `--mk-${name.replace(/[A-Z]/g, (c) => `-${c.toLowerCase()}`)}`;
    root.style.setProperty(variable, value);
    root.style.setProperty(`${variable}-rgb`, triplet(value));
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

export function toggleColorMode() {
  setColorMode(mode === 'dark' ? 'light' : 'dark');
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
