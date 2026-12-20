import { describe, expect, it } from 'vitest';
import { themes } from './themes';
import type { Palette } from './monokai';

/** WCAG 2 relative luminance of `#rrggbb`. */
function luminance(hex: string): number {
  const channel = (i: number) => {
    const c = Number.parseInt(hex.slice(1 + 2 * i, 3 + 2 * i), 16) / 255;
    return c <= 0.03928 ? c / 12.92 : ((c + 0.055) / 1.055) ** 2.4;
  };
  return 0.2126 * channel(0) + 0.7152 * channel(1) + 0.0722 * channel(2);
}

/** WCAG 2 contrast ratio of two `#rrggbb` colours. */
function contrast(a: string, b: string): number {
  const [hi, lo] = [luminance(a), luminance(b)].sort((x, y) => y - x);
  return (hi + 0.05) / (lo + 0.05);
}

/** Colours used for text, in the editor and the UI. */
const text: (keyof Palette)[] = [
  'foreground',
  'muted',
  'commentText',
  'redText',
  'orangeText',
  'yellowText',
  'greenText',
  'cyanText',
  'purpleText',
];
/** What text sits on: pages and editors, bars and menus, the editor's active line and hovered rows. */
const grounds: (keyof Palette)[] = ['background', 'surface', 'lineHighlight'];

describe('palette contrast', () => {
  for (const theme of themes) {
    it(`${theme.label} text is at least 4.5:1 (WCAG AA)`, () => {
      for (const fg of text) {
        for (const bg of grounds) {
          const ratio = contrast(theme.palette[fg], theme.palette[bg]);
          expect(ratio, `${fg} on ${bg}`).toBeGreaterThanOrEqual(4.5);
        }
      }
    });
  }

  for (const theme of themes) {
    it(`${theme.label} labels on filled buttons are at least 4.5:1`, () => {
      // controls.css: .btn-primary draws background-coloured labels on the text green.
      expect(contrast(theme.palette.background, theme.palette.greenText)).toBeGreaterThanOrEqual(4.5);
    });
  }
});
