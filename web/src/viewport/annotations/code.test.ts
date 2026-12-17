import { describe, expect, it } from 'vitest';
import { calloutCode, labelCode, luaString, strokeCode, strokePieces } from './code';

describe('annotation code', () => {
  it('rounds and thins stroke points, keeping both ends', () => {
    const points = [0.10004, 0.2, 0.1001, 0.2001, 0.2, 0.3, 0.2001, 0.3];
    expect(strokePieces(points)).toEqual([[0.1, 0.2, 0.2, 0.3, 0.2, 0.3]]);
  });

  it('splits strokes at pen lifts and drops lone points', () => {
    const points = [0.1, 0.1, 0.2, 0.2, Number.NaN, Number.NaN, 0.5, 0.5, Number.NaN, Number.NaN, 0.7, 0.7, 0.8, 0.8];
    expect(strokePieces(points)).toEqual([[0.1, 0.1, 0.2, 0.2], [0.5, 0.5], [0.7, 0.7, 0.8, 0.8]]);
  });

  it('writes one pl:stroke per piece with the pen as options', () => {
    const lines = strokeCode({ color: '#F92672', width: 8, points: [0.1, 0.2, 0.3, 0.4, Number.NaN, Number.NaN, 0.5, 0.6] });
    expect(lines).toEqual([
      'pl:stroke({ 0.1, 0.2, 0.3, 0.4 }, { color = 0xf92672, width = 8 })',
      'pl:stroke({ 0.5, 0.6 }, { color = 0xf92672, width = 8 })',
    ]);
  });

  it('quotes label text as a Lua string', () => {
    expect(luaString("it's $2\\pi$\n")).toBe("'it\\'s $2\\\\pi$\\n'");
    expect(labelCode(0.12345, 0.5, '$V$', '#a6e22e')).toBe("pl:label(0.123, 0.5, '$V$', { color = 0xa6e22e })");
  });

  it('anchors a text callout at the picked world point', () => {
    expect(calloutCode([1.23456, -0.5, 2], '#66d9ef')).toBe("pl:callout(1.235, -0.5, 2, 'Text', { color = 0x66d9ef })");
  });
});
