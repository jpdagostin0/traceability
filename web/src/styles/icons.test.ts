import { readdirSync, readFileSync } from 'node:fs';
import { describe, expect, it } from 'vitest';
import codepoints from 'bootstrap-icons/font/bootstrap-icons.json';

const src = new URL('../', import.meta.url);
const css = readFileSync(new URL('./icons.css', import.meta.url), 'utf8');

/** Every `bi-*` class named in the app's sources. */
function usedIcons(): Set<string> {
  const used = new Set<string>();
  for (const file of readdirSync(src, { recursive: true, encoding: 'utf8' })) {
    if (!/\.tsx?$/.test(file) || file.endsWith('.test.ts')) continue;
    for (const [, name] of readFileSync(new URL(file, src), 'utf8').matchAll(/\bbi-([a-z0-9-]+)/g)) used.add(name);
  }
  return used;
}

/** The icon rules in icons.css: name to code point. */
function definedIcons(): Map<string, number> {
  const rules = css.matchAll(/\.bi-([a-z0-9-]+)::before \{\s*content: '\\([0-9a-f]+)';/g);
  return new Map(Array.from(rules, ([, name, hex]) => [name, Number.parseInt(hex, 16)]));
}

describe('icons.css', () => {
  it('has the right glyph for every icon the markup uses, and no others', () => {
    const table = codepoints as Record<string, number>;
    const defined = definedIcons();
    const used = usedIcons();
    for (const name of used) {
      expect(table[name], `bi-${name} is not a Bootstrap icon`).toBeDefined();
      expect(defined.get(name), `bi-${name} is missing from icons.css`).toBe(table[name]);
    }
    expect([...defined.keys()].filter((name) => !used.has(name))).toEqual([]);
  });
});
