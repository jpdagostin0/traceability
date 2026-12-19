// The listener's narration preferences, kept in localStorage.
import { useSyncExternalStore } from 'react';
import { z } from 'zod';
import { pitchShape } from './pitch';
import type { VoiceChoice } from './protocol';

/** Speakers in the libritts_r voice. */
export const speakerCount = 904;

/**
 * The first four sound most like 3Blue1Brown's narrator, whose captions the
 * ported chapters speak: every speaker read the same sentences, and these
 * ranked highest by speaker-embedding similarity (resemblyzer) to a clip of
 * the video, then by pitch and brightness close to his (549 first: 140 Hz
 * median against his 146 Hz, the same spectral centroid). The other four are
 * the clearest of the 904 (quietest noise floor, no clipping, even pace).
 */
export const curatedSpeakers: { id: number; name: string }[] = [
  { id: 549, name: 'Sage' },
  { id: 442, name: 'Ellis' },
  { id: 758, name: 'Reid' },
  { id: 848, name: 'Miles' },
  { id: 422, name: 'Iris' },
  { id: 253, name: 'Owen' },
  { id: 266, name: 'Maya' },
  { id: 172, name: 'June' },
];

const settingsSchema = z.object({
  speaker: z.int().min(0).max(speakerCount - 1).catch(curatedSpeakers[0].id),
  speed: z.number().min(0.75).max(1.5).catch(1),
  muted: z.boolean().catch(false),
  subtitles: z.boolean().catch(true),
  /** Reshape a calibrated voice's pitch to 3Blue1Brown's narrator's (`pitch.ts`). */
  grantPitch: z.boolean().catch(true),
});

/** Voice, speed, mute, subtitles and pitch reshaping. */
export type NarrationSettings = z.infer<typeof settingsSchema>;

/** Versioned so a change of default voice reaches everyone. */
const key = 'traceability.narration.v2';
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
      // Only what the listener changed: page presets stay out of storage.
      localStorage.setItem(key, JSON.stringify(settingsSchema.parse({ ...load(), ...patch })));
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

/** The voice the settings choose: the speaker, with the Grant-like pitch where it applies. */
export function voiceChoice(settings: NarrationSettings): VoiceChoice {
  return { speaker: settings.speaker, pitch: pitchShape(settings.speaker, settings.grantPitch) };
}

/** The current narration settings. */
export function useNarrationSettings(): NarrationSettings {
  return useSyncExternalStore(narrationSettings.subscribe, narrationSettings.get, narrationSettings.get);
}
