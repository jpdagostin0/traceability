import { dark, light, type Palette } from './monokai';

/** Whether a theme is dark or light. */
export type ColorMode = 'dark' | 'light';

/** A UI theme: a palette and whether it is dark, which Bootstrap, CodeMirror and the viewport follow. */
export interface Theme {
  /** Stored in localStorage and in `<html data-theme>`. */
  id: string;
  label: string;
  mode: ColorMode;
  palette: Palette;
}

/**
 * Every theme the menu offers, default first. index.html repeats each id,
 * mode and background so the first paint has the right colours; a test keeps
 * the two in step.
 */
export const themes: readonly Theme[] = [
  { id: 'monokai-dark', label: 'Monokai Dark', mode: 'dark', palette: dark },
  { id: 'monokai-light', label: 'Monokai Light', mode: 'light', palette: light },
];

/** Values stored by the old light/dark switch. */
const legacy: Record<string, string> = { dark: 'monokai-dark', light: 'monokai-light' };

/** The theme for a stored value, migrating old ones; null for anything unknown. */
export function themeById(id: string | null): Theme | null {
  if (id === null) return null;
  const current = legacy[id] ?? id;
  return themes.find((theme) => theme.id === current) ?? null;
}

/** The first theme of `mode`. */
export function themeForMode(mode: ColorMode): Theme {
  return themes.find((theme) => theme.mode === mode) ?? themes[0];
}
