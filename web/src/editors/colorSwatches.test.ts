import { describe, expect, it } from 'vitest';
import { latexColors, luaColors, type ColorSyntax } from './colorSwatches';

const found = (syntaxes: ColorSyntax[], text: string) =>
  syntaxes.flatMap((s) => [...text.matchAll(s.pattern)].map((m) => m.groups!.hex));

describe('colour literals', () => {
  it('finds Lua integers and quoted hex strings', () => {
    expect(found(luaColors, "local c = 0xa6e22e; s = '#F92672'; n = #abcdef; x = 0x1234567")).toEqual(['a6e22e', 'F92672']);
  });

  it('writes picked colours back in the same notation', () => {
    expect(luaColors[0].write('66d9ef', '0XA6E22E')).toBe('0X66D9EF');
    expect(luaColors[0].write('66d9ef', '0xa6e22e')).toBe('0x66d9ef');
    expect(luaColors[1].write('66d9ef', '#f92672')).toBe('#66d9ef');
  });

  it('finds xcolor HTML colours in LaTeX', () => {
    expect(found(latexColors, '\\definecolor{mk}{HTML}{A6E22E} #fd971f')).toEqual(['A6E22E', 'fd971f']);
  });
});
