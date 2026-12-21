// The Bevy view: owns the one canvas it renders into for the whole page
// lifetime and moves it between panels without restarting the app.
import viewWasm from '../wasm/view/pipeline_view_bg.wasm?url';
import { gpuPowerPreference, renderScale } from './gpu';
import { preferRgba, presentByReadback, wantsReadback, type Presenter } from './readback';
import type { ViewProgress } from './types';

/**
 * Size of the view's wasm in bytes, read at build time (vite.config.ts); 0
 * when it was missing. Compressed responses carry no usable Content-Length.
 */
declare const __VIEW_WASM_BYTES__: number;

/** How far the view got in starting, as reported to the engine; it says when it is ready itself. */
export type ViewStatus =
  | { status: 'loading'; progress: ViewProgress }
  | { status: 'unsupported' | 'failed'; message: string };

type ViewModule = typeof import('../wasm/view/pipeline_view.js');

/** Name of the DOM event the view dispatches on `window` when it panics. */
const panicEvent = 'pipeline-view-panic';

/** Download progress is reported in steps of this many bytes (0.1 MB, what the label shows). */
const progressStep = 100_000;

/** The wasm's size: the response's when it is not compressed, else the one read at build time. */
function expectedSize(response: Response): number | null {
  const length = Number(response.headers.get('Content-Length'));
  if (!response.headers.get('Content-Encoding') && length > 0) return length;
  return __VIEW_WASM_BYTES__ > 0 ? __VIEW_WASM_BYTES__ : null;
}

/**
 * Downloads and compiles the view's wasm, counting the bytes as they
 * arrive; compiling streams off the main thread. Undefined when that fails
 * (bad response, network error): the module's own loader then tries again.
 */
async function compileView(signal: AbortSignal, onProgress: (progress: ViewProgress) => void): Promise<WebAssembly.Module | undefined> {
  try {
    const response = await fetch(viewWasm, { signal });
    if (!response.ok || !response.body) return undefined;
    const total = expectedSize(response);
    let loaded = 0;
    const counted = response.body.pipeThrough(
      new TransformStream<Uint8Array, Uint8Array>({
        transform(chunk, controller) {
          const before = Math.floor(loaded / progressStep);
          loaded += chunk.byteLength;
          if (Math.floor(loaded / progressStep) !== before) onProgress({ stage: 'download', loaded, total });
          controller.enqueue(chunk);
        },
        flush: () => onProgress({ stage: 'compile', loaded, total }),
      }),
    );
    // A fresh response: the server's may lack the MIME type compileStreaming insists on.
    return await WebAssembly.compileStreaming(new Response(counted, { headers: { 'Content-Type': 'application/wasm' } }));
  } catch (error) {
    if (signal.aborted) throw error;
    return undefined;
  }
}

/**
 * Why this page cannot run the view at all, checked without loading it; null
 * when it may (the adapter can still be missing).
 */
export function viewUnsupported(): string | null {
  // WebGPU exists only in secure contexts, and a frame is secure only if
  // every page around it is: an embed on an http:// page has no WebGPU.
  if (!window.isSecureContext) {
    return window.self === window.top
      ? '3D needs a secure page: open Traceability over https (or localhost).'
      : '3D needs a secure page: the page embedding this must be served over https (or localhost).';
  }
  if (!(navigator as Navigator & { gpu?: GPU }).gpu) {
    return 'This browser does not support WebGPU. Use a recent Chrome or Edge, or a browser with WebGPU enabled, to see the 3D view.';
  }
  return null;
}

/** Loads the view module and owns its canvas, queueing what is sent before it runs. */
export class ViewHost {
  /** What `mount` moves into a panel: the canvas and the overlays drawn above it. */
  readonly stage = document.createElement('div');
  /** Absolutely positioned layer above the canvas for inline editors. */
  readonly overlay = document.createElement('div');
  /** Last pointer press over the canvas, in stage pixels. */
  lastPointer = { x: 0, y: 0 };
  /** Where the pointer last moved over the stage, in stage pixels. */
  pointer = { x: 0, y: 0 };
  /** Whether a pointer button pressed on the stage is still held. */
  dragging = false;

  private readonly canvas = document.createElement('canvas');
  /**
   * Holds the canvas: smaller than the stage by the render scale and
   * stretched back over it, so the view renders fewer pixels.
   */
  private readonly sizer = document.createElement('div');
  private scale = 1;
  /** Shows the frames when they are read back instead of presented (see readback.ts). */
  private readonly screen = document.createElement('canvas');
  private presenter: Presenter | null = null;
  private readonly parking = document.createElement('div');
  private module: ViewModule | null = null;
  private pendingFrame: Uint8Array | null = null;
  /** Whether the stage is on screen; frames for a hidden stage wait in `pendingFrame`. */
  private onScreen = false;
  /** Commands sent before the view started, by kind: only the latest of each matters. */
  private pendingCommands = new Map<string, Uint8Array>();

  constructor(
    private readonly onEvent: (bytes: Uint8Array) => void,
    private readonly onStatus: (status: ViewStatus) => void,
  ) {
    this.canvas.id = 'pipeline-view-canvas';
    this.canvas.style.display = 'block';
    this.canvas.style.outline = 'none';
    this.canvas.style.touchAction = 'none';
    this.canvas.addEventListener('contextmenu', (event) => event.preventDefault());
    const onStage = (event: PointerEvent) => {
      const box = this.stage.getBoundingClientRect();
      return { x: event.clientX - box.left, y: event.clientY - box.top };
    };
    this.stage.addEventListener(
      'pointerdown',
      (event) => {
        this.lastPointer = onStage(event);
        this.dragging = true;
      },
      { capture: true },
    );
    // The button may come up outside the stage.
    for (const type of ['pointerup', 'pointercancel'] as const) {
      window.addEventListener(type, () => (this.dragging = false), { capture: true });
    }
    this.stage.addEventListener('pointermove', (event) => (this.pointer = onStage(event)), { capture: true });
    Object.assign(this.stage.style, { position: 'relative', width: '100%', height: '100%', overflow: 'hidden' });
    Object.assign(this.overlay.style, { position: 'absolute', inset: '0', pointerEvents: 'none' });
    Object.assign(this.sizer.style, { position: 'absolute', left: '0', top: '0', width: '100%', height: '100%', transformOrigin: '0 0' });
    this.sizer.append(this.canvas);
    this.stage.append(this.sizer, this.overlay);
    // The canvas is sized from its parent in device pixels (Bevy, winit), so
    // shrinking the sizer and scaling it back up lowers the render resolution.
    // Device pixels: also fires when the page moves to a screen of another pixel ratio.
    new ResizeObserver(() => this.fitScale()).observe(this.stage, { box: 'device-pixel-content-box' });
    new IntersectionObserver((entries) => this.setOnScreen(entries.at(-1)!.isIntersecting)).observe(this.stage);
    document.addEventListener('visibilitychange', () => this.setOnScreen(this.onScreen));

    // Bevy sizes the canvas from its parent, so the parked stage keeps a real size.
    Object.assign(this.parking.style, {
      position: 'fixed',
      left: '-10000px',
      top: '0',
      width: '320px',
      height: '240px',
      visibility: 'hidden',
      pointerEvents: 'none',
    });
    this.parking.setAttribute('aria-hidden', 'true');
    this.parking.append(this.stage);
    document.body.append(this.parking);
  }

  /** Renders the view at `renderScale` of the stage's device pixels. */
  private fitScale() {
    const scale = renderScale(this.stage.clientWidth, this.stage.clientHeight, devicePixelRatio || 1);
    if (Math.abs(scale - this.scale) < 1e-3) return;
    this.scale = scale;
    const size = `${scale * 100}%`;
    Object.assign(this.sizer.style, { width: size, height: size, transform: scale === 1 ? '' : `scale(${1 / scale})` });
    this.module?.render_scale(scale);
  }

  /** Whether the stage is visible; frames held while it was not are shown on its return. */
  private setOnScreen(intersecting: boolean) {
    this.onScreen = intersecting;
    if (this.visible && this.pendingFrame && this.module) {
      this.module.frame(this.pendingFrame);
      this.pendingFrame = null;
    }
  }

  private get visible() {
    return this.onScreen && document.visibilityState === 'visible';
  }

  /**
   * True while the frame rendered last still waits to be shown: a new frame
   * now would be rendered and dropped unseen. `onDrain` says when it clears.
   */
  get backlogged(): boolean {
    return this.presenter?.backlogged ?? false;
  }

  /** Calls `listener` once the view can take another frame (see `backlogged`). */
  onDrain(listener: () => void) {
    if (!this.presenter) listener();
    else this.presenter.onDrain(listener);
  }

  /** Moves the stage into `host`; the returned function parks it again. */
  mount(host: HTMLElement): () => void {
    host.append(this.stage);
    return () => {
      if (this.stage.parentElement === host) this.parking.append(this.stage);
    };
  }

  /** Checks for WebGPU, then loads and runs the view; reports the outcome through `onStatus`. */
  async start() {
    const unsupported = viewUnsupported();
    if (unsupported) {
      this.onStatus({ status: 'unsupported', message: unsupported });
      return;
    }
    const gpu = (navigator as Navigator & { gpu: GPU }).gpu;

    // The view's code downloads and compiles while the adapter is checked and the editors start.
    const download = new AbortController();
    const report = (progress: ViewProgress) => {
      if (!download.signal.aborted) this.onStatus({ status: 'loading', progress });
    };
    const loading = Promise.all([import('../wasm/view/pipeline_view.js'), compileView(download.signal, report)]);
    loading.catch(() => undefined);
    // The adapter Bevy will pick too (it is told the same preference).
    const powerPreference = gpuPowerPreference();
    const adapter = await gpu.requestAdapter({ powerPreference }).catch(() => null);
    if (!adapter) {
      download.abort();
      this.onStatus({
        status: 'unsupported',
        message: 'WebGPU is available but no GPU adapter was found. It may be disabled or blocklisted for this GPU.',
      });
      return;
    }

    if (wantsReadback(adapter)) {
      Object.assign(this.screen.style, { position: 'absolute', inset: '0', width: '100%', height: '100%', pointerEvents: 'none' });
      this.sizer.after(this.screen);
      this.presenter = presentByReadback(this.canvas, this.screen);
      preferRgba(gpu);
    }

    window.addEventListener(panicEvent, (event) => {
      this.onStatus({ status: 'failed', message: `The 3D view crashed: ${(event as CustomEvent<string>).detail}` });
    });
    try {
      // Instantiated right away: the editors have mounted by the time the
      // module arrives, and waiting for an idle period only added blocking time.
      const [module, compiled] = await loading;
      report({ stage: 'gpu', loaded: 0, total: null });
      await module.default(compiled && { module_or_path: compiled });
      module.run(`#${this.canvas.id}`, (bytes: Uint8Array) => this.onEvent(bytes), powerPreference === 'low-power');
      module.render_scale(this.scale);
      this.module = module;
    } catch (error) {
      this.onStatus({ status: 'failed', message: `The 3D view could not start: ${String(error)}` });
      return;
    }
    for (const command of this.pendingCommands.values()) this.module.command(command);
    this.pendingCommands.clear();
    if (this.pendingFrame && this.visible) {
      this.module.frame(this.pendingFrame);
      this.pendingFrame = null;
    }
  }

  /** Shows a `ScriptResponse` holding a `Frame`; while the stage is hidden only the newest is kept for later. */
  frame(bytes: Uint8Array) {
    if (this.module && this.visible) this.module.frame(bytes);
    else this.pendingFrame = bytes;
  }

  /** Applies a `ViewCommand`; `kind` names what it replaces while the view is starting. */
  command(bytes: Uint8Array, kind: string) {
    if (this.module) {
      this.module.command(bytes);
    } else {
      this.pendingCommands.delete(kind);
      this.pendingCommands.set(kind, bytes);
    }
  }
}
