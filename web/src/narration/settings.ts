// The listener's narration preferences, kept in localStorage.
import { useSyncExternalStore } from 'react';
import { z } from 'zod';

/** Speakers in the libritts_r voice. */
export const speakerCount = 904;

/**
 * Clear voices from the 904, picked by ear: four women's and four men's,
 * close to a steady textbook reading pace.
 */
export const curatedSpeakers: { id: number; name: string }[] = [
  { id: 3, name: 'Ada' },
  { id: 0, name: 'Ben' },
];

const settingsSchema = z.object({
  speaker: z.int().min(0).max(speakerCount - 1).catch(0),
  speed: z.number().min(0.75).max(1.5).catch(1),
  muted: z.boolean().catch(false),
  subtitles: z.boolean().catch(true),
});

/** Voice, speed, mute and subtitles. */
export type NarrationSettings = z.infer<typeof settingsSchema>;

const key = 'traceability.narration';
const defaults: NarrationSettings = settingsSchema.parse({});

function load(): NarrationSettings {
  try {
    const stored = localStorage.getItem(key);
    return stored ? settingsSchema.parse(JSON.parse(stored)) : defaults;
  } catch {
    return defaults;
  }
}

let current: NarrationSettings | null = null;
const listeners = new Set<() => void>();

/** The narration settings store. */
export const narrationSettings = {
  get(): NarrationSettings {
    current ??= load();
    return current;
  },
  set(patch: Partial<NarrationSettings>) {
    narrationSettings.preset(patch);
    try {
      localStorage.setItem(key, JSON.stringify(current));
    } catch {
      // Storage may be full or disabled; the settings still hold for this page.
    }
  },
  /** Changes the settings for this page only (embed options, the player API), without storing them. */
  preset(patch: Partial<NarrationSettings>) {
    current = settingsSchema.parse({ ...narrationSettings.get(), ...patch });
    listeners.forEach((listener) => listener());
  },
  subscribe(listener: () => void) {
    listeners.add(listener);
    return () => {
      listeners.delete(listener);
    };
  },
};

/** The current narration settings. */
export function useNarrationSettings(): NarrationSettings {
  return useSyncExternalStore(narrationSettings.subscribe, narrationSettings.get, narrationSettings.get);
}
