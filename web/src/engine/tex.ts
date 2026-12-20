// TeX to glyph outlines for `pl:text`, in the script worker. MathJax
// typesets to SVG; every path (and rule) goes to the script stage with the
// transform that places it and the colour `\color` gave it, and lyon fills
// them there (crates/script/src/drawing/text.rs has the format).
import { mathjax } from '@mathjax/src/js/mathjax.js';
import { TeX } from '@mathjax/src/js/input/tex.js';
import { SVG } from '@mathjax/src/js/output/svg.js';
import { liteAdaptor } from '@mathjax/src/js/adaptors/liteAdaptor.js';
import { RegisterHTMLHandler } from '@mathjax/src/js/handlers/html.js';
import type { LiteElement } from '@mathjax/src/js/adaptors/lite/Element.js';
import '@mathjax/src/js/input/tex/base/BaseConfiguration.js';
import '@mathjax/src/js/input/tex/ams/AmsConfiguration.js';
import '@mathjax/src/js/input/tex/boldsymbol/BoldsymbolConfiguration.js';
import '@mathjax/src/js/input/tex/color/ColorConfiguration.js';
import '@mathjax/src/js/input/tex/textmacros/TextMacrosConfiguration.js';
import { MathJaxNewcmFont } from '@mathjax/mathjax-newcm-font/js/svg.js';

/** An SVG affine transform `[a, b, c, d, e, f]`. */
export type Matrix = [number, number, number, number, number, number];

/** MathJax font units (1000 per em, y down after its flip) to em units, y up. */
const fontUnits: Matrix = [0.001, 0, 0, -0.001, 0, 0];

/**
 * Glyph ranges MathJax loads on demand, fetched up front so typesetting stays
 * synchronous (`latin`: accented letters such as the ö of Schrödinger, which
 * came out as a blank otherwise; bold, italic, monospace and sans-serif text,
 * which a lazy load would lay out with guessed sizes on first play).
 */
const preloaded = ['latin', 'double-struck', 'calligraphic', 'script', 'fraktur', 'arrows', 'symbols', 'accents', 'math', 'marrows', 'mshapes', 'latin-b', 'latin-i', 'latin-bi', 'monospace', 'sans-serif', 'greek'];

const dynamicFiles = import.meta.glob('/node_modules/@mathjax/mathjax-newcm-font/mjs/svg/dynamic/*.js');

export function multiply(m: Matrix, n: Matrix): Matrix {
  return [
    m[0] * n[0] + m[2] * n[1],
    m[1] * n[0] + m[3] * n[1],
    m[0] * n[2] + m[2] * n[3],
    m[1] * n[2] + m[3] * n[3],
    m[0] * n[4] + m[2] * n[5] + m[4],
    m[1] * n[4] + m[3] * n[5] + m[5],
  ];
}

/** The matrix of an SVG `transform` attribute (translate, scale, matrix, rotate). */
export function parseTransform(transform: string): Matrix {
  let m: Matrix = [1, 0, 0, 1, 0, 0];
  for (const [, name, args] of transform.matchAll(/(\w+)\s*\(([^)]*)\)/g)) {
    const v = args!.split(/[\s,]+/).filter(Boolean).map(Number);
    let n: Matrix;
    if (name === 'translate') n = [1, 0, 0, 1, v[0] ?? 0, v[1] ?? 0];
    else if (name === 'scale') n = [v[0] ?? 1, 0, 0, v[1] ?? v[0] ?? 1, 0, 0];
    else if (name === 'matrix' && v.length === 6) n = v as Matrix;
    else if (name === 'rotate') {
      const a = ((v[0] ?? 0) * Math.PI) / 180;
      n = [Math.cos(a), Math.sin(a), -Math.sin(a), Math.cos(a), 0, 0];
    } else continue;
    m = multiply(m, n);
  }
  return m;
}

/**
 * One output line per path: the matrix, a tab, the path data, and when
 * `\color` set one, a tab and the CSS colour the path inherits.
 */
export function collectPaths(root: LiteElement, base: Matrix = fontUnits): string {
  const lines: string[] = [];
  const walk = (node: LiteElement, m: Matrix, inherited: string) => {
    const attrs = node.attributes ?? {};
    let here = m;
    if (node.kind === 'svg' && node !== root) here = multiply(here, [1, 0, 0, 1, Number(attrs.x ?? 0), Number(attrs.y ?? 0)]);
    if (typeof attrs.transform === 'string') here = multiply(here, parseTransform(attrs.transform));
    // `currentColor` is the drawing's own colour (SVG's `color`), not the
    // enclosing fill: `\textcolor{currentColor}` inside a transparent group shows.
    const own = attrs.fill === 'currentColor' ? '' : attrs.fill;
    const fill = typeof own === 'string' && own !== 'none' ? own : inherited;
    const color = fill ? `\t${fill}` : '';
    if (node.kind === 'path' && typeof attrs.d === 'string') {
      lines.push(`${here.join(' ')}\t${attrs.d}${color}`);
    } else if (node.kind === 'rect') {
      const [x, y, w, h] = ['x', 'y', 'width', 'height'].map((k) => Number(attrs[k] ?? 0)) as [number, number, number, number];
      lines.push(`${here.join(' ')}\tM${x} ${y}H${x + w}V${y + h}H${x}Z${color}`);
    }
    for (const child of node.children ?? []) {
      if ((child as LiteElement).kind && (child as LiteElement).kind !== '#text') walk(child as LiteElement, here, fill);
    }
  };
  walk(root, base, '');
  return lines.join('\n');
}

/** Typesets TeX to outlines; one per worker. */
export class TexRenderer {
  private readonly adaptor = liteAdaptor();
  private readonly doc;
  /** Resolves once the preloaded glyph ranges are in. */
  readonly ready: Promise<void>;

  constructor() {
    mathjax.asyncLoad = (name: string) => {
      const file = name.split('/').pop()!.replace(/(\.js)?$/, '.js');
      const load = dynamicFiles[`/node_modules/@mathjax/mathjax-newcm-font/mjs/svg/dynamic/${file}`];
      return load ? load() : Promise.reject(new Error(`no MathJax font file ${file}`));
    };
    RegisterHTMLHandler(this.adaptor);
    this.doc = mathjax.document('', {
      InputJax: new TeX({ packages: ['base', 'ams', 'boldsymbol', 'textmacros', 'color'] }),
      OutputJax: new SVG({ fontData: MathJaxNewcmFont, fontCache: 'none', linebreaks: { inline: false } }),
    });
    const font = (this.doc.outputJax as unknown as { font: MathJaxNewcmFont }).font;
    const files = (MathJaxNewcmFont as unknown as { dynamicFiles: Record<string, unknown> }).dynamicFiles;
    this.ready = Promise.all(
      preloaded.filter((name) => files[name]).map((name) => font.loadDynamicFile(files[name] as Parameters<typeof font.loadDynamicFile>[0])),
    ).then(
      () => undefined,
      (error: unknown) => console.warn('MathJax glyphs failed to load', error),
    );
  }

  /**
   * Outlines of inline TeX, or null when it fails. Glyphs MathJax still has
   * to load come out missing; they are fetched for later frames.
   */
  toPaths(tex: string): string | null {
    try {
      const node = this.doc.convert(tex, { display: false }) as LiteElement;
      const svg = this.adaptor.firstChild(node) as LiteElement | null;
      return svg ? collectPaths(svg) : null;
    } catch (error) {
      if ((error as { retry?: Promise<unknown> }).retry) return null;
      console.warn('TeX failed', tex, error);
      return null;
    }
  }
}
