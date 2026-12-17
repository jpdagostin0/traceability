import { useState } from 'react';
import { usePalette, useTheme } from '../theme/colorMode';
import type { Palette as Colors } from '../theme/monokai';

/** Element id of the palette section; `#/docs/colors` links to it. */
export const paletteAnchor = 'doc-colors';
/** Docs route target of the palette section. */
export const paletteTarget = 'colors';

const names: { key: keyof Colors; name: string }[] = [
  { key: 'red', name: 'Red' },
  { key: 'orange', name: 'Orange' },
  { key: 'yellow', name: 'Yellow' },
  { key: 'green', name: 'Green' },
  { key: 'cyan', name: 'Cyan' },
  { key: 'purple', name: 'Purple' },
  { key: 'foreground', name: 'Foreground' },
  { key: 'comment', name: 'Comment' },
  { key: 'background', name: 'Background' },
];

/** `#a6e22e` -> `0xa6e22e`, the integer `pass:setColor` takes. */
const luaLiteral = (hex: string) => `0x${hex.slice(1).toLowerCase()}`;

/** The active theme's colours as swatches; a click copies the Lua literal or the hex code. */
export function Palette() {
  const palette = usePalette();
  const theme = useTheme();
  const [copied, setCopied] = useState<string | null>(null);

  const copy = (text: string) => {
    void navigator.clipboard
      ?.writeText(text)
      .then(() => setCopied(text))
      .catch(() => setCopied(null));
  };

  return (
    <section className="docs-ref docs-palette" id={paletteAnchor}>
      <h1 className="docs-ref-title">Colours</h1>
      <p>
        The {theme.label} palette. Scripts take colours as <code>0xRRGGBB</code> integers, for example{' '}
        <code>pass:setColor({luaLiteral(palette.green)})</code>. Click a swatch to copy its Lua literal, or the hex code
        to copy that.
      </p>
      <ul className="palette-grid">
        {names.map(({ key, name }) => {
          const hex = palette[key];
          const lua = luaLiteral(hex);
          return (
            <li key={key} className="palette-item" data-color={key}>
              <button
                type="button"
                className="palette-swatch"
                style={{ background: hex }}
                title={`Copy ${lua}`}
                aria-label={`Copy ${name} as ${lua}`}
                onClick={() => copy(lua)}
              />
              <span className="palette-name">{name}</span>
              <button type="button" className="palette-code" title={`Copy ${hex}`} onClick={() => copy(hex)}>
                {hex}
              </button>
              <button type="button" className="palette-code" title={`Copy ${lua}`} onClick={() => copy(lua)}>
                {lua}
              </button>
              {(copied === hex || copied === lua) && (
                <span className="palette-copied" role="status">
                  <i className="bi bi-check2" aria-hidden /> Copied {copied}
                </span>
              )}
            </li>
          );
        })}
      </ul>
    </section>
  );
}
