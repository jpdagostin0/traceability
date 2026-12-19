import { beforeEach, describe, expect, it, vi } from 'vitest';

const storage = new Map<string, string>();
vi.stubGlobal('localStorage', {
  getItem: (key: string) => storage.get(key) ?? null,
  setItem: (key: string, value: string) => storage.set(key, value),
  removeItem: (key: string) => storage.delete(key),
});

describe('narrationSettings', () => {
  beforeEach(() => {
    storage.clear();
    vi.resetModules();
  });

  it('starts from the first curated voice with subtitles on', async () => {
    const { curatedSpeakers, narrationSettings } = await import('./settings');
    expect(narrationSettings.get()).toEqual({ speaker: curatedSpeakers[0].id, speed: 1, muted: false, subtitles: true });
  });

  it('stores what the listener changes, not page presets', async () => {
    const { narrationSettings } = await import('./settings');
    narrationSettings.preset({ subtitles: false });
    narrationSettings.set({ speed: 1.2 });
    expect(narrationSettings.get()).toMatchObject({ speed: 1.2, subtitles: false });
    expect(JSON.parse(storage.get('traceability.narration.v2')!)).toMatchObject({ speed: 1.2, subtitles: true });
  });

  it('replaces bad stored values with defaults', async () => {
    storage.set('traceability.narration.v2', JSON.stringify({ speaker: 5000, speed: 'fast', muted: true }));
    const { narrationSettings } = await import('./settings');
    expect(narrationSettings.get()).toMatchObject({ speaker: 549, speed: 1, muted: true });
  });
});
