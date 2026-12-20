import { describe, expect, it } from 'vitest';
import { multiply, parseTransform, TexRenderer } from './tex';

describe('parseTransform', () => {
  it('composes translate and scale left to right', () => {
    expect(parseTransform('translate(605,363) scale(0.707)')).toEqual([0.707, 0, 0, 0.707, 605, 363]);
    expect(parseTransform('scale(1,-1)')).toEqual([1, 0, 0, -1, 0, 0]);
    expect(multiply([2, 0, 0, 2, 1, 1], [1, 0, 0, 1, 3, 4])).toEqual([2, 0, 0, 2, 7, 9]);
  });
});

describe('TexRenderer', () => {
  const tex = new TexRenderer();

  it('returns one placed path per glyph, in em units with y up', async () => {
    await tex.ready;
    const out = tex.toPaths('\\text{Hi}')!;
    const lines = out.split('\n');
    expect(lines).toHaveLength(2);
    const [matrix, d] = lines[1]!.split('\t');
    // The `i` sits 0.75 em to the right; MathJax's flip and ours cancel out.
    expect(matrix!.split(' ').map(Number)).toEqual([0.001, 0, 0, 0.001, 0.75, 0]);
    expect(d).toMatch(/^M/);
  });

  it('turns fraction bars into rectangles', async () => {
    await tex.ready;
    const out = tex.toPaths('\\frac{1}{2}')!;
    expect(out.split('\n').some((line) => /\tM[\d.-]+ [\d.-]+H[\d.-]+V[\d.-]+H[\d.-]+Z$/.test(line))).toBe(true);
  });

  it('passes \\color on to the paths it colours', async () => {
    await tex.ready;
    const lines = tex.toPaths('a\\textcolor{#83C167}{b}')!.split('\n');
    expect(lines.map((line) => line.split('\t')[2] ?? null)).toEqual([null, '#83C167']);
  });

  it('draws currentColor in the drawing colour inside a transparent group', async () => {
    await tex.ready;
    const lines = tex.toPaths('\\textcolor{transparent}{\\textcolor{currentColor}{a} \\over b}')!.split('\n');
    // a in the drawing colour, b and the bar transparent.
    expect(lines.map((line) => line.split('\t')[2] ?? null)).toEqual([null, 'transparent', 'transparent']);
  });

  it('has the preloaded glyph ranges', async () => {
    await tex.ready;
    expect(tex.toPaths('\\mathbb{R}')).toMatch(/\t/);
  });

  it('typesets accented letters at once, one glyph each', async () => {
    await tex.ready;
    expect(tex.toPaths('\\text{Schrödinger}')?.split('\n')).toHaveLength(11);
    expect(tex.toPaths('\\text{Fourier, Poincaré, Hôpital}')).not.toBeNull();
  });

  it('typesets the alphabets scenes use without loading glyphs on demand', async () => {
    await tex.ready;
    const loads: string[] = [];
    const warn = console.warn;
    console.warn = (...args: unknown[]) => void loads.push(args.map(String).join(' '));
    try {
      for (const source of ['\\mathbb R^2 \\to \\mathbb R^3', '\\mathfrak{g} \\mathcal{L} \\mathscr{F} \\perp']) {
        const out = tex.toPaths(source);
        expect(out, source).not.toBeNull();
        expect(out!.split('\n').length, source).toBeGreaterThan(2);
      }
    } finally {
      console.warn = warn;
    }
    expect(loads).toEqual([]);
  });

  it('loads bold and sans-serif glyphs on demand', async () => {
    await tex.ready;
    let out = tex.toPaths('\\boldsymbol{x} + \\mathsf{A}');
    for (let tries = 0; out === null && tries < 50; tries++) {
      await new Promise((resolve) => setTimeout(resolve, 20));
      out = tex.toPaths('\\boldsymbol{x} + \\mathsf{A}');
    }
    expect(out!.split('\n')).toHaveLength(3);
  });
});
