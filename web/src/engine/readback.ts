// Shows a WebGPU canvas by copying each frame out through a buffer into a 2D
// canvas, instead of letting the browser present it.
//
// Chromium on Linux with a real GPU often fails to present WebGPU canvases on
// Wayland: depending on the GPU and flags the canvas stays black or blank,
// or the whole window turns black. Rendering and buffer readback still work,
// so frames are read back and drawn with putImageData, which every browser
// composites correctly. A 1800x800 frame costs about 3 ms to read back.

// WebGPU flag values; TypeScript's DOM library types the API but not these globals.
const textureCopySrc = 0x01;
const textureRenderAttachment = 0x10;
const bufferMapRead = 0x01;
const bufferCopyDst = 0x08;
const mapRead = 0x01;

interface Staging {
  buffer: GPUBuffer;
  bytesPerRow: number;
  width: number;
  height: number;
}

/**
 * Makes `getContext('webgpu')` on `source` return a context that renders into
 * an offscreen texture and draws every finished frame into `target`.
 * Call before anything asks `source` for a context.
 */
export function presentByReadback(source: HTMLCanvasElement, target: HTMLCanvasElement): void {
  const output = target.getContext('2d', { alpha: false })!;
  let config: GPUCanvasConfiguration | null = null;
  let texture: GPUTexture | null = null;
  let staging: Staging | null = null;
  let busy = false;
  let scheduled = false;

  const ensureTexture = () => {
    const width = Math.max(1, source.width);
    const height = Math.max(1, source.height);
    if (texture && texture.width === width && texture.height === height) return texture;
    texture?.destroy();
    texture = config!.device.createTexture({
      size: [width, height],
      format: config!.format,
      usage: (config!.usage ?? textureRenderAttachment) | textureCopySrc,
      viewFormats: config!.viewFormats ? [...config!.viewFormats] : [],
    });
    return texture;
  };

  const ensureStaging = (width: number, height: number) => {
    if (staging && staging.width === width && staging.height === height) return staging;
    staging?.buffer.destroy();
    const bytesPerRow = Math.ceil((width * 4) / 256) * 256;
    staging = {
      buffer: config!.device.createBuffer({ size: bytesPerRow * height, usage: bufferCopyDst | bufferMapRead }),
      bytesPerRow,
      width,
      height,
    };
    return staging;
  };

  const copyOut = async () => {
    scheduled = false;
    if (busy || !config || !texture) return;
    busy = true;
    const { device } = config;
    const frame = texture;
    const swapRedBlue = config.format.startsWith('bgra');
    const target = ensureStaging(frame.width, frame.height);
    try {
      const encoder = device.createCommandEncoder();
      encoder.copyTextureToBuffer({ texture: frame }, { buffer: target.buffer, bytesPerRow: target.bytesPerRow }, [
        target.width,
        target.height,
      ]);
      device.queue.submit([encoder.finish()]);
      await target.buffer.mapAsync(mapRead);
      const rows = new Uint8Array(target.buffer.getMappedRange());
      const image = new ImageData(target.width, target.height);
      const pixels = new Uint32Array(image.data.buffer);
      for (let y = 0; y < target.height; y++) {
        const row = new Uint32Array(rows.buffer, rows.byteOffset + y * target.bytesPerRow, target.width);
        const out = y * target.width;
        if (swapRedBlue) {
          for (let x = 0; x < target.width; x++) {
            const p = row[x]!;
            pixels[out + x] = (p & 0xff00ff00) | ((p >>> 16) & 0xff) | ((p & 0xff) << 16) | 0xff000000;
          }
        } else {
          for (let x = 0; x < target.width; x++) pixels[out + x] = row[x]! | 0xff000000;
        }
      }
      target.buffer.unmap();
      if (output.canvas.width !== target.width || output.canvas.height !== target.height) {
        output.canvas.width = target.width;
        output.canvas.height = target.height;
      }
      output.putImageData(image, 0, 0);
    } catch {
      // A lost device or a resize mid-copy drops this frame; the next one follows.
      if (staging?.buffer.mapState === 'mapped') staging.buffer.unmap();
    } finally {
      busy = false;
    }
  };

  const context = {
    canvas: source,
    configure(next: GPUCanvasConfiguration) {
      config = next;
      texture?.destroy();
      texture = null;
    },
    unconfigure() {
      config = null;
      texture?.destroy();
      texture = null;
    },
    getConfiguration: () => config,
    getCurrentTexture() {
      if (!config) throw new DOMException('The context is not configured.', 'InvalidStateError');
      const current = ensureTexture();
      // The renderer submits the frame later in this same task.
      if (!scheduled) {
        scheduled = true;
        queueMicrotask(() => void copyOut());
      }
      return current;
    },
  };

  const getContext = source.getContext.bind(source);
  source.getContext = ((kind: string, options?: unknown) =>
    kind === 'webgpu' ? context : getContext(kind as '2d', options as CanvasRenderingContext2DSettings)) as typeof source.getContext;
}

/**
 * Whether frames should be read back rather than presented. `?present=native`
 * or `?present=readback` in the page URL overrides the guess.
 */
export function wantsReadback(adapter: GPUAdapter): boolean {
  const forced = new URLSearchParams(location.search).get('present');
  if (forced === 'native') return false;
  if (forced === 'readback') return true;
  const software = adapter.info.isFallbackAdapter || adapter.info.vendor === 'google';
  return /Linux/.test(navigator.userAgent) && !/Android/.test(navigator.userAgent) && !software;
}
