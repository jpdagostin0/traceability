import { readFileSync } from 'node:fs';
import { describe, expect, it } from 'vitest';
import { themeById, themes } from './themes';

const html = readFileSync(new URL('../../index.html', import.meta.url), 'utf8');

describe('themes', () => {
  it('are all known to the no-flash script in index.html', () => {
    for (const theme of themes) {
      expect(html).toContain(`'${theme.id}': ['${theme.mode}', '${theme.palette.background}']`);
    }
  });

  it('migrate the old light/dark values', () => {
    expect(themeById('dark')?.id).toBe('monokai-dark');
    expect(themeById('light')?.id).toBe('monokai-light');
    expect(themeById('monokai-light')?.label).toBe('Monokai Light');
    expect(themeById('nope')).toBeNull();
    expect(themeById(null)).toBeNull();
  });
});
