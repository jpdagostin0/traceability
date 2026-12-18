// The Bevy view: owns the one canvas it renders into for the whole page
// lifetime and moves it between panels without restarting the app.
import viewWasm from '../wasm/view/pipeline_view_bg.wasm?url';
import { presentByReadback, wantsReadback } from './readback';

/** How far the view got in starting, as reported to the engine. */
export type ViewStatus =
  | { status: 'loading' }
  | { status: 'ready'; adapter: string }
  | { status: 'unsupported' | 'failed'; message: string };

type ViewModule = typeof import('../wasm/view/pipeline_view.js');

/** Name of the DOM event the view dispatches on `window` when it panics. */
const panicEvent = 'pipeline-view-panic';

/**
 * Downloads and compiles the view's wasm; compiling streams off the main
 * thread. Undefined when streaming fails (e.g. a server without the wasm
 * MIME type): the module's own loader then fetches it again.
 */
async function compileView(signal: AbortSignal): Promise<WebAssembly.Module | undefined> {
  try {
    return await WebAssembly.compileStreaming(fetch(viewWasm, { signal }));
  } catch (error) {
    if (signal.aborted) throw error;
    return undefined;
  }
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
  /** Shows the frames when they are read back instead of presented (see readback.ts). */
  private readonly screen = document.createElement('canvas');
  private readonly parking = document.createElement('div');
  private module: ViewModule | null = null;
  private pendingFrame: Uint8Array | null = null;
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
    this.stage.append(this.canvas, this.overlay);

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

  /** Moves the stage into `host`; the returned function parks it again. */
  mount(host: HTMLElement): () => void {
    host.append(this.stage);
    return () => {
      if (this.stage.parentElement === host) this.parking.append(this.stage);
    };
  }

  /** Checks for WebGPU, then loads and runs the view; reports the outcome through `onStatus`. */
  async start() {
    const gpu = (navigator as Navigator & { gpu?: GPU }).gpu;
    if (!gpu) {
      this.onStatus({
        status: 'unsupported',
        message:
          'This browser does not support WebGPU. Use a recent Chrome or Edge, or a browser with WebGPU enabled, to see the 3D view.',
      });
      return;
    }
    // The view's code downloads and compiles while the adapter is checked and the editors start.
    const download = new AbortController();
    const loading = Promise.all([import('../wasm/view/pipeline_view.js'), compileView(download.signal)]);
    loading.catch(() => undefined);
    // The adapter Bevy will pick too (it asks for high performance).
    const adapter = await gpu.requestAdapter({ powerPreference: 'high-performance' }).catch(() => null);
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
      this.canvas.after(this.screen);
      presentByReadback(this.canvas, this.screen);
    }

    window.addEventListener(panicEvent, (event) => {
      this.onStatus({ status: 'failed', message: `The 3D view crashed: ${(event as CustomEvent<string>).detail}` });
    });
    try {
      // Instantiated right away: the editors have mounted by the time the
      // module arrives, and waiting for an idle period only added blocking time.
      const [module, compiled] = await loading;
      await module.default(compiled && { module_or_path: compiled });
      module.run(`#${this.canvas.id}`, (bytes: Uint8Array) => this.onEvent(bytes));
      this.module = module;
    } catch (error) {
      this.onStatus({ status: 'failed', message: `The 3D view could not start: ${String(error)}` });
      return;
    }
    for (const command of this.pendingCommands.values()) this.module.command(command);
    this.pendingCommands.clear();
    if (this.pendingFrame) this.module.frame(this.pendingFrame);
    this.pendingFrame = null;
  }

  /** Shows a `ScriptResponse` holding a `Frame`. */
  frame(bytes: Uint8Array) {
    if (this.module) this.module.frame(bytes);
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
