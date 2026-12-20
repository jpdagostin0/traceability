import type { Engine, StillOptions, ViewSpec } from '../engine/types';
import { aspect } from './view';

/**
 * Whether a still rendered under `shown` may stand in (dimmed) while the one
 * for `key` renders: the same time and camera, only the size or the scene
 * revision differ. A still of another view would show the wrong picture.
 */
export function sameView(shown: string, key: string): boolean {
  return shown.split('|')[0] === key.split('|')[0];
}

/** Stills kept as object URLs; the oldest are revoked beyond this. */
const capacity = 24;

/** Widest still a figure asks for, in pixels. */
export const maxStillWidth = 1600;

interface Entry {
  promise: Promise<string>;
  url: string | null;
}

const entries = new Map<string, Entry>();

/** Cache key: the same spec at the same size and scene revision looks the same. */
export function stillKey(spec: ViewSpec, size: StillOptions, revision: number): string {
  const { time, camera } = spec;
  const values = [time, camera.yaw, camera.pitch, camera.radius, ...camera.focus].map((v) => v.toFixed(4));
  return `${values.join(',')}|${size.width}x${size.height}|${revision}`;
}

function evict() {
  for (const [key, entry] of entries) {
    if (entries.size <= capacity) return;
    // Pending entries stay: someone is waiting for them.
    if (!entry.url) continue;
    entries.delete(key);
    URL.revokeObjectURL(entry.url);
  }
}

/** The URL of a cached still, if it has finished rendering. */
export function cachedStill(key: string): string | null {
  return entries.get(key)?.url ?? null;
}

/**
 * An object URL of the still at `spec`, rendered once per key. Failures are
 * not cached, so the next request tries again.
 */
export function requestStill(engine: Engine, spec: ViewSpec, size: StillOptions, revision: number): Promise<string> {
  const key = stillKey(spec, size, revision);
  const hit = entries.get(key);
  if (hit) {
    // Most recently used goes last.
    entries.delete(key);
    entries.set(key, hit);
    return hit.promise;
  }
  const entry: Entry = {
    url: null,
    promise: engine.renderStill(spec, size).then(
      (blob) => {
        entry.url = URL.createObjectURL(blob);
        evict();
        return entry.url;
      },
      (error: unknown) => {
        entries.delete(key);
        throw error;
      },
    ),
  };
  entries.set(key, entry);
  return entry.promise;
}

/** Still size for a figure displayed `cssWidth` pixels wide: twice that, 4:3, capped. */
export function stillSize(cssWidth: number): StillOptions {
  const width = Math.min(maxStillWidth, Math.max(16, Math.round(cssWidth * 2)));
  return { width, height: Math.round(width * aspect) };
}
