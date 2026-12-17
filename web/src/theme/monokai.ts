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
  /**
   * The comment and accent colours as text: the same hues, lightened (dark)
   * or darkened (light) to at least 4.5:1 on background, surface and
   * lineHighlight. The plain accents stay as they are for scene colours,
   * strokes, fills and borders.
   */
  commentText: string;
  redText: string;
  orangeText: string;
  yellowText: string;
  greenText: string;
  cyanText: string;
  purpleText: string;
}

/** Monokai. */
export const dark: Palette = {
  background: '#272822',
  surface: '#1e1f1c',
  border: '#3b3c35',
  foreground: '#f8f8f2',
  muted: '#9d9d98',
  selection: '#49483e',
  lineHighlight: '#33342c',
  comment: '#75715e',
  red: '#f92672',
  orange: '#fd971f',
  yellow: '#e6db74',
  green: '#a6e22e',
  cyan: '#66d9ef',
  purple: '#ae81ff',
  commentText: '#a19d8a',
  redText: '#fb6b9f',
  orangeText: '#fd971f',
  yellowText: '#e6db74',
  greenText: '#a6e22e',
  cyanText: '#66d9ef',
  purpleText: '#b186ff',
};

/** A light Monokai variant on warm paper. */
export const light: Palette = {
  background: '#fdf9f3',
  surface: '#f3efe7',
  border: '#d8d2c7',
  foreground: '#2c232e',
  muted: '#6d686a',
  selection: '#e3dcd0',
  lineHighlight: '#f1ece3',
  comment: '#a59fa0',
  red: '#ce4770',
  orange: '#d4572b',
  yellow: '#b16803',
  green: '#218871',
  cyan: '#2473b6',
  purple: '#6851a2',
  commentText: '#6f6869',
  redText: '#c0335e',
  orangeText: '#b24924',
  yellowText: '#9a5b03',
  greenText: '#1d7763',
  cyanText: '#226dac',
  purpleText: '#6851a2',
};

/** By colour mode, for code that only distinguishes dark from light (the viewport, PDF export). */
export const palettes = { dark, light };
