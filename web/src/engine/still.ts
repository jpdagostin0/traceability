// Waiting for `Still` answers from the view and turning them into PNG files.
import type { StillImage } from './messages';

/** Milliseconds the view gets to answer one `RenderStill`. */
const stillTimeout = 15000;

/** Matches `Still` events to the `RenderStill` commands waiting for them. */
export class StillWaiters {
  private nextId = 1;
  private readonly waiting = new Map<number, (still: StillImage | null) => void>();

  /** A fresh id and a promise for its answer; null when the view never answered. */
  next(): { id: number; answer: Promise<StillImage | null> } {
    const id = this.nextId++;
    const answer = new Promise<StillImage | null>((resolve) => {
      const timer = window.setTimeout(() => this.settle(id, null), stillTimeout);
      this.waiting.set(id, (still) => {
        clearTimeout(timer);
        resolve(still);
      });
    });
    return { id, answer };
  }

  /** Hands a `Still` event to the command waiting for it. */
  receive(still: StillImage) {
    this.settle(still.id, still);
  }

  private settle(id: number, still: StillImage | null) {
    const resolve = this.waiting.get(id);
    this.waiting.delete(id);
    resolve?.(still);
  }
}

// A CPU-backed context: with some GPUs, Chromium reads GPU-backed 2D canvases
// back as transparent black, which would encode an empty image.
const cpuBacked: CanvasRenderingContext2DSettings = { willReadFrequently: true };

/** Encodes straight-alpha RGBA rows, top row first, as a PNG. */
export async function encodePng(width: number, height: number, rgba: Uint8Array): Promise<Blob> {
  const pixels = new ImageData(new Uint8ClampedArray(rgba), width, height);
  if (typeof OffscreenCanvas !== 'undefined') {
    const canvas = new OffscreenCanvas(width, height);
    canvas.getContext('2d', cpuBacked)!.putImageData(pixels, 0, 0);
    return canvas.convertToBlob({ type: 'image/png' });
  }
  const canvas = document.createElement('canvas');
  canvas.width = width;
  canvas.height = height;
  canvas.getContext('2d', cpuBacked)!.putImageData(pixels, 0, 0);
  return new Promise((resolve, reject) =>
    canvas.toBlob((blob) => (blob ? resolve(blob) : reject(new Error('The still could not be encoded.'))), 'image/png'),
  );
}
