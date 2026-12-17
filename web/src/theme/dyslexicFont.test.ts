import { readFileSync } from 'node:fs';
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest';

const html = readFileSync(new URL('../../index.html', import.meta.url), 'utf8');

/** A fresh copy of the module, as a new page load would evaluate it. */
async function load() {
  vi.resetModules();
  return import('./dyslexicFont');
}

describe('dyslexic font option', () => {
  const storage = new Map<string, string>();
  const classes = new Set<string>();

  beforeEach(() => {
    storage.clear();
    classes.clear();
    vi.stubGlobal('localStorage', {
      getItem: (key: string) => storage.get(key) ?? null,
      setItem: (key: string, value: string) => storage.set(key, value),
      removeItem: (key: string) => storage.delete(key),
    });
    vi.stubGlobal('document', {
      documentElement: {
        classList: { toggle: (name: string, on: boolean) => (on ? classes.add(name) : classes.delete(name)) },
      },
    });
  });

  afterEach(() => {
    vi.unstubAllGlobals();
  });

  it('is off by default and stores nothing', async () => {
    const font = await load();
    expect(font.getDyslexicFont()).toBe(false);
    expect(classes.has(font.dyslexicFontClass)).toBe(false);
    expect(storage.size).toBe(0);
  });

  it('persists across page loads and sets the class', async () => {
    const first = await load();
    first.setDyslexicFont(true);
    expect(storage.get(first.dyslexicFontKey)).toBe('on');
    expect(classes.has(first.dyslexicFontClass)).toBe(true);

    classes.clear();
    const second = await load();
    expect(second.getDyslexicFont()).toBe(true);
    expect(classes.has(second.dyslexicFontClass)).toBe(true);

    second.setDyslexicFont(false);
    expect(storage.has(second.dyslexicFontKey)).toBe(false);
    expect(classes.has(second.dyslexicFontClass)).toBe(false);
  });

  it('is applied by the no-flash script in index.html', async () => {
    const font = await load();
    expect(html).toContain(`localStorage.getItem('${font.dyslexicFontKey}') === 'on'`);
    expect(html).toContain(`root.classList.add('${font.dyslexicFontClass}')`);
  });
});
