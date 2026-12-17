// The Monokai palettes every surface of the app draws from: Bootstrap variables,
// CodeMirror themes, the typeset page and the Bevy viewport.

/** The colours of one theme. */
export interface Palette {
  background: string;
  /** Panels, toolbars and gutters. */
  surface: string;
  border: string;
  foreground: string;
  muted: string;
  selection: string;
  lineHighlight: string;
  comment: string;
  red: string;
  orange: string;
  yellow: string;
  green: string;
  cyan: string;
  purple: string;
}

/** Monokai. */
export const dark: Palette = {
  background: '#272822',
  surface: '#1e1f1c',
  border: '#3b3c35',
  foreground: '#f8f8f2',
  muted: '#90908a',
  selection: '#49483e',
  lineHighlight: '#3e3d32',
  comment: '#75715e',
  red: '#f92672',
  orange: '#fd971f',
  yellow: '#e6db74',
  green: '#a6e22e',
  cyan: '#66d9ef',
  purple: '#ae81ff',
};

/** A light Monokai variant on warm paper. */
export const light: Palette = {
  background: '#fdf9f3',
  surface: '#f3efe7',
  border: '#d8d2c7',
  foreground: '#2c232e',
  muted: '#8f8a8c',
  selection: '#e3dcd0',
  lineHighlight: '#f1ece3',
  comment: '#a59fa0',
  red: '#ce4770',
  orange: '#d4572b',
  yellow: '#b16803',
  green: '#218871',
  cyan: '#2473b6',
  purple: '#6851a2',
};

/** By colour mode, for code that only distinguishes dark from light (the viewport, PDF export). */
export const palettes = { dark, light };
