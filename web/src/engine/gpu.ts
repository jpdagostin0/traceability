// How hard the page drives the GPU: which adapter, at what resolution and
// frame rate. Scenes are mostly flat vector drawings that an integrated GPU
// renders easily; waking a laptop's discrete GPU for them costs battery.

/** Where `gpuPowerPreference` reads a lasting choice from. */
export const gpuPreferenceKey = 'traceability.gpu';

function override(name: string): string | null {
  try {
    return new URLSearchParams(location.search).get(name);
  } catch {
    return null;
  }
}

/**
 * The adapter to ask for: `low-power` (the integrated GPU on hybrid laptops)
 * unless `?gpu=high-performance` or localStorage `traceability.gpu` says
 * otherwise. The view and the narration voice both use it.
 */
export function gpuPowerPreference(): GPUPowerPreference {
  let stored: string | null = null;
  try {
    stored = localStorage.getItem(gpuPreferenceKey);
  } catch {
    // Storage may be disabled; the default holds.
  }
  const value = override('gpu') ?? stored;
  return value === 'high-performance' || value === 'high' ? 'high-performance' : 'low-power';
}

/**
 * Device pixels per CSS pixel the view renders at. Above this, sharper
 * frames are hard to tell apart at viewing distance but cost the square in
 * fill, multisampling and readback. `?dpr=<n>` overrides it.
 */
export const maxRenderDpr = 1.5;

/** Device pixels the view renders at most, whatever the panel's size (a 4K panel full screen is 8 Mpx). */
export const maxRenderPixels = 3_000_000;

/**
 * The factor (at most 1) the view's resolution is scaled by for a host of
 * `width` x `height` CSS pixels at `dpr` device pixels per CSS pixel.
 */
export function renderScale(width: number, height: number, dpr: number): number {
  const forced = Number(override('dpr'));
  const cap = forced > 0 ? forced : maxRenderDpr;
  let scale = Math.min(1, cap / dpr);
  const pixels = width * height * (dpr * scale) ** 2;
  if (!(forced > 0) && pixels > maxRenderPixels) scale *= Math.sqrt(maxRenderPixels / pixels);
  return scale;
}

/**
 * Frames per second playback renders at most: 60 (scenes are made at 30 or
 * 60, a 120 Hz panel gains nothing), 30 on battery. `?fps=<n>` overrides it.
 */
export function maxFrameRate(onBattery: boolean): number {
  const forced = Number(override('fps'));
  if (forced > 0) return forced;
  return onBattery ? 30 : 60;
}

interface Battery extends EventTarget {
  charging: boolean;
}

/** Calls `listener` with whether the device runs on battery, now and on every change. */
export function watchBattery(listener: (onBattery: boolean) => void): void {
  const nav = navigator as Navigator & { getBattery?: () => Promise<Battery> };
  if (!nav.getBattery) return;
  nav
    .getBattery()
    .then((battery) => {
      const report = () => listener(!battery.charging);
      report();
      battery.addEventListener('chargingchange', report);
    })
    .catch(() => undefined);
}
