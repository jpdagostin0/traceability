import { useSyncExternalStore } from 'react';
import { storageKeys } from './defaults';

/** What the bottom bar shows besides playback and the scrubber; Stats/Timeline toggles them. */
export interface BarSettings {
  /** Volume, area and track values at the playhead. */
  measurements: boolean;
  /** The sampled volume curve behind the scrubber. */
  curve: boolean;
  /** Script time per frame, frames per second and triangles. */
  frameStats: boolean;
}

const defaults: BarSettings = { measurements: true, curve: true, frameStats: false };

function load(): BarSettings {
  try {
    return { ...defaults, ...(JSON.parse(localStorage.getItem(storageKeys.bar) ?? '{}') as Partial<BarSettings>) };
  } catch {
    return defaults;
  }
}

let settings = load();
const listeners = new Set<() => void>();

/** Changes and persists one setting. */
export function setBarSetting(key: keyof BarSettings, value: boolean) {
  settings = { ...settings, [key]: value };
  try {
    localStorage.setItem(storageKeys.bar, JSON.stringify(settings));
  } catch {
    // The setting then lasts for this page only.
  }
  for (const listener of listeners) listener();
}

const subscribe = (listener: () => void) => {
  listeners.add(listener);
  return () => {
    listeners.delete(listener);
  };
};

/** The current bar settings; re-renders on each change. */
export function useBarSettings(): BarSettings {
  return useSyncExternalStore(subscribe, () => settings);
}
