import { useSyncExternalStore } from 'react';
import type { Palette } from './monokai';
import { themeById, themeForMode, themes, type ColorMode, type Theme } from './themes';

export { themes, type ColorMode, type Theme };

/** localStorage key of the theme id, or of a legacy 'light' / 'dark' value. */
const key = 'traceability.color-mode';
const listeners = new Set<() => void>();

function initial(): Theme {
  let stored: string | null = null;
  try {
    stored = localStorage.getItem(key);
  } catch {
    // Storage may be disabled; fall back to the system preference.
  }
  return themeById(stored) ?? themeForMode(matchMedia('(prefers-color-scheme: light)').matches ? 'light' : 'dark');
}

let theme: Theme = initial();

/** `#rrggbb` as the `r, g, b` triplet Bootstrap's `*-rgb` variables expect. */
function triplet(hex: string): string {
  const value = Number.parseInt(hex.slice(1), 16);
  return `${value >> 16}, ${(value >> 8) & 0xff}, ${value & 0xff}`;
}

/** Sets `palette` on `style` as `--mk-*` variables, each with an `--mk-*-rgb` triplet. */
export function setPaletteVariables(style: CSSStyleDeclaration, palette: Palette) {
  for (const [name, value] of Object.entries(palette)) {
    const variable = `--mk-${name.replace(/[A-Z]/g, (c) => `-${c.toLowerCase()}`)}`;
    style.setProperty(variable, value);
    style.setProperty(`${variable}-rgb`, triplet(value));
  }
}

function apply() {
  const root = document.documentElement;
  root.dataset.bsTheme = theme.mode;
  root.dataset.theme = theme.id;
  root.style.backgroundColor = theme.palette.background;
  root.style.colorScheme = theme.mode;
  setPaletteVariables(root.style, theme.palette);
}

apply();

function getTheme(): Theme {
  return theme;
}

/** Switches to the theme `id` (an unknown id is ignored); `remember` keeps it for later visits. */
export function setTheme(id: string, remember = true) {
  const next = themeById(id);
  if (!next) return;
  theme = next;
  try {
    if (remember) localStorage.setItem(key, next.id);
  } catch {
    // The choice then lasts for this page only.
  }
  apply();
  listeners.forEach((listener) => listener());
}

/** Whether the active theme is dark or light. */
export function getColorMode(): ColorMode {
  return theme.mode;
}

/** Switches to the first theme of `mode`. */
export function setColorMode(mode: ColorMode) {
  setTheme(themeForMode(mode).id);
}

function subscribeTheme(listener: () => void): () => void {
  listeners.add(listener);
  return () => listeners.delete(listener);
}

/** The active theme; also mirrored on `<html data-theme data-bs-theme>` and `--mk-*` CSS variables. */
export function useTheme(): Theme {
  return useSyncExternalStore(subscribeTheme, getTheme);
}

/** `getColorMode` as a hook. */
export function useColorMode(): ColorMode {
  return useSyncExternalStore(subscribeTheme, getColorMode);
}

/** The active theme's palette. */
export function usePalette(): Palette {
  return useTheme().palette;
}
