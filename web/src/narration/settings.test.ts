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
    expect(narrationSettings.get()).toEqual({ speaker: curatedSpeakers[0].id, speed: 1, muted: false, subtitles: true, grantPitch: true });
  });

  it('stores what the listener changes, not page presets', async () => {
    const { narrationSettings } = await import('./settings');
    narrationSettings.preset({ subtitles: false });
    narrationSettings.set({ speed: 1.2 });
    expect(narrationSettings.get()).toMatchObject({ speed: 1.2, subtitles: false });
    expect(JSON.parse(storage.get('traceability.narration.v2')!)).toMatchObject({ speed: 1.2, subtitles: true });
  });

  it('keeps the pitch toggle, on for settings stored before it existed', async () => {
    storage.set('traceability.narration.v2', JSON.stringify({ speaker: 442, speed: 1.1, muted: false, subtitles: true }));
    const { narrationSettings } = await import('./settings');
    expect(narrationSettings.get().grantPitch).toBe(true);
    narrationSettings.set({ grantPitch: false });
    expect(JSON.parse(storage.get('traceability.narration.v2')!)).toMatchObject({ speaker: 442, grantPitch: false });
    vi.resetModules();
    expect((await import('./settings')).narrationSettings.get().grantPitch).toBe(false);
  });

  it('chooses the voice with its pitch mapping', async () => {
    const { narrationSettings, voiceChoice } = await import('./settings');
    expect(voiceChoice(narrationSettings.get())).toEqual({
      speaker: 549,
      pitch: { speakerMedianHz: 132.2, targetMedianHz: 127.9, k: expect.closeTo(1.344, 3) },
    });
    expect(voiceChoice({ ...narrationSettings.get(), grantPitch: false })).toEqual({ speaker: 549, pitch: null });
    expect(voiceChoice({ ...narrationSettings.get(), speaker: 7 })).toEqual({ speaker: 7, pitch: null });
  });

  it('replaces bad stored values with defaults', async () => {
    storage.set('traceability.narration.v2', JSON.stringify({ speaker: 5000, speed: 'fast', muted: true }));
    const { narrationSettings } = await import('./settings');
    expect(narrationSettings.get()).toMatchObject({ speaker: 549, speed: 1, muted: true });
  });
});
