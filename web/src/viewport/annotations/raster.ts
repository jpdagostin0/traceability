// Turns the annotation element into RGBA pixels: HTML-in-Canvas where the
// browser has it, html-to-image elsewhere.
import { getFontEmbedCSS, toPixelData } from 'html-to-image';

export type RasterMode = 'html-in-canvas' | 'html-to-image';

export interface Rasterizer {
  readonly mode: RasterMode;
  /** Asks for a new raster; `fonts` when the text (and so the fonts it needs) changed. */
  invalidate(fonts?: boolean): void;
}

/** The HTML-in-Canvas additions this module uses (WICG html-in-canvas). */
interface DrawableCanvas extends HTMLCanvasElement {
  requestPaint(): void;
}
interface ElementDrawingContext extends CanvasRenderingContext2D {
  drawElementImage(element: Element, dx: number, dy: number, dw: number, dh: number): void;
}

function supportsHtmlInCanvas(): boolean {
  return (
    typeof CanvasRenderingContext2D !== 'undefined' &&
    'drawElementImage' in CanvasRenderingContext2D.prototype &&
    'requestPaint' in HTMLCanvasElement.prototype
  );
}

/** Keeps `element` laid out and painted but out of sight. */
function park(element: HTMLElement) {
  // The wrapper carries the hiding styles so a cloning rasteriser does not copy them.
  const parking = document.createElement('div');
  Object.assign(parking.style, {
    position: 'fixed',
    left: '0',
    top: '0',
    zIndex: '-1',
    pointerEvents: 'none',
    // Clipped rather than moved off-screen or hidden, so the browser keeps painting it.
    clipPath: 'inset(50%)',
  });
  parking.setAttribute('aria-hidden', 'true');
  parking.append(element);
  document.body.append(parking);
}

function htmlInCanvas(surface: HTMLElement, size: number, onPixels: (rgba: Uint8ClampedArray) => void): Rasterizer {
  const canvas = document.createElement('canvas') as DrawableCanvas;
  canvas.width = size;
  canvas.height = size;
  // `content="drawable"` is the current spelling, `layoutsubtree` the earlier one.
  canvas.setAttribute('content', 'drawable');
  canvas.setAttribute('layoutsubtree', '');
  surface.setAttribute('drawable', '');
  canvas.append(surface);
  park(canvas);

  const ctx = canvas.getContext('2d', { willReadFrequently: true }) as ElementDrawingContext;
  // The browser fires `paint` once per rendering update in which the element's
  // snapshot changed, which is exactly when the texture needs replacing.
  canvas.addEventListener('paint', () => {
    ctx.reset();
    ctx.drawElementImage(surface, 0, 0, size, size);
    onPixels(ctx.getImageData(0, 0, size, size).data);
  });
  return { mode: 'html-in-canvas', invalidate: () => canvas.requestPaint() };
}

function htmlToImage(surface: HTMLElement, size: number, onPixels: (rgba: Uint8ClampedArray) => void): Rasterizer {
  park(surface);
  let scheduled = false;
  let busy = false;
  let again = false;
  let fontCss: string | null = null;

  const run = async () => {
    scheduled = false;
    busy = true;
    try {
      // Embedding fonts fetches them; only redo it when the text changed.
      fontCss ??= await getFontEmbedCSS(surface);
      const options = { width: size, height: size, pixelRatio: 1, backgroundColor: '#ffffff' };
      onPixels(await toPixelData(surface, { ...options, fontEmbedCSS: fontCss }));
    } catch (error) {
      console.warn('annotation layer: rasterising failed', error);
    } finally {
      busy = false;
      if (again) {
        again = false;
        schedule();
      }
    }
  };
  const schedule = () => {
    if (busy) again = true;
    else if (!scheduled) {
      scheduled = true;
      requestAnimationFrame(() => void run());
    }
  };
  return {
    mode: 'html-to-image',
    invalidate(fonts) {
      if (fonts) fontCss = null;
      schedule();
    },
  };
}

/**
 * Keeps `surface` laid out off screen and hands its pixels to `onPixels`
 * after every `invalidate`, using HTML-in-Canvas unless `prefer` rules it out
 * or the browser lacks it.
 */
export function createRasterizer(
  surface: HTMLElement,
  size: number,
  prefer: RasterMode | 'auto',
  onPixels: (rgba: Uint8ClampedArray) => void,
): Rasterizer {
  const rasterizer =
    prefer !== 'html-to-image' && supportsHtmlInCanvas()
      ? htmlInCanvas(surface, size, onPixels)
      : htmlToImage(surface, size, onPixels);
  // Text laid out before its web font arrived has to be drawn again.
  document.fonts?.addEventListener('loadingdone', () => rasterizer.invalidate(true));
  return rasterizer;
}
