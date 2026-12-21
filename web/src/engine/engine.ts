// The engine behind the playground: script worker, Bevy view, playback clock
// and annotation layer, exposed to React as one store.
import { getColorMode } from '../theme/colorMode';
import { palettes } from '../theme/monokai';
import { calloutCode, calloutPlaceholder, labelCode, strokeCode } from '../viewport/annotations/code';
import { cameraAt } from './cameraPath';
import { maxFrameRate, watchBattery } from './gpu';
import { resolveParams, sameParams } from './params';
import { AnnotationLayer } from '../viewport/annotations/layer';
import { LabelInput } from '../viewport/annotations/labelInput';
import { CalloutOverlay } from '../viewport/overlay/callouts';
import { describeHover } from '../viewport/overlay/hover';
import type { RasterMode } from '../viewport/annotations/raster';
import {
  decodeFrame,
  decodeInfo,
  decodeObj,
  decodeSamples,
  decodeViewEvent,
  renderStill as renderStillCommand,
  resetCamera,
  responseError,
  responseLogs,
  setCamera,
  setTexture,
  setTheme,
  setTool,
  type PickEvent,
  type ScriptCall,
  type StillImage,
} from './messages';
import { ScriptClient, ScriptFailure, spawnScriptWorker } from './script';
import { encodePng, StillWaiters } from './still';
import type {
  AnnotationSink,
  Engine,
  EngineState,
  ObjExport,
  ParamValues,
  Pen,
  ProjectFile,
  SceneShape,
  ScriptInfo,
  ScriptProblem,
  StillOptions,
  Stroke,
  ViewSpec,
} from './types';
import { ViewHost, viewUnsupported, type ViewStatus } from './view';
import type { ScriptResponse } from '../proto/pipeline';

export interface EngineOptions {
  /** Creates the script worker; replaceable for development without the script stage. */
  spawnScript?: () => Worker;
  /** Milliseconds a script request may run before the worker is replaced. */
  timeout?: number;
  /** How the annotation layer is rasterised; `auto` prefers HTML-in-Canvas. */
  raster?: RasterMode | 'auto';
  /**
   * Leaves the view (its 5 MB wasm and the GPU) alone until `startView`;
   * scripts run meanwhile. Status is `idle`, or `unsupported` at once on a
   * page that cannot run the view.
   */
  deferView?: boolean;
}

const maxLogs = 500;
/** The project file a scene's voice and subtitles come from. */
const narrationFile = 'narration.vtt';
const timelineSamples = 128;
/**
 * Default for `EngineOptions.timeout`: room for a full-length ported video to
 * load (a 17-minute scene takes about 3 s natively, more in the browser on a
 * busy machine) while a runaway script is still stopped.
 */
const scriptTimeout = 20000;
/** Longest playback step in seconds, so a stall (hidden tab, breakpoint) resumes instead of skipping ahead. */
const maxTickStep = 0.25;
/** Quiet milliseconds after the last annotation texture before stills count as stale. */
const textureSettle = 300;
/** Quiet milliseconds after the last parameter change before the timeline is sampled again. */
const paramSettle = 250;

/** Creates the engine and starts its script worker and view. */
export function createEngine(options: EngineOptions = {}): Engine {
  const deferredProblem = options.deferView ? viewUnsupported() : null;
  let state: EngineState = {
    status: options.deferView ? (deferredProblem ? 'unsupported' : 'idle') : 'loading',
    statusMessage: deferredProblem,
    progress: options.deferView ? null : { stage: 'download', loaded: 0, total: null },
    adapter: null,
    info: null,
    time: 0,
    playing: false,
    frame: null,
    samples: null,
    problem: null,
    logs: [],
    tool: 'orbit',
    pen: { color: palettes.dark.red, width: 8 },
    camera: null,
    orbit: true,
    frameTime: null,
    sceneRevision: 0,
    params: {},
    held: false,
    narration: null,
  };
  const listeners = new Set<() => void>();

  /** Resolved on the next change of state or of the script stage; stills wait on it. */
  let wakeups: (() => void)[] = [];
  const changed = () => new Promise<void>((resolve) => wakeups.push(resolve));
  function wake() {
    const due = wakeups;
    wakeups = [];
    due.forEach((resolve) => resolve());
  }

  /** Replaces the state only when a field actually changed, so selectors stay stable. */
  const set = (patch: Partial<EngineState>) => {
    const differs = (Object.keys(patch) as (keyof EngineState)[]).some((key) => !Object.is(state[key], patch[key]));
    if (!differs) return;
    state = { ...state, ...patch };
    listeners.forEach((listener) => listener());
    wake();
  };

  const bumpScene = () => set({ sceneRevision: state.sceneRevision + 1 });
  /** Strokes and labels send a texture per change; stills go stale once they settle. */
  let textureTimer = 0;
  let stroking = false;
  const textureChanged = () => {
    clearTimeout(textureTimer);
    if (!stroking) textureTimer = window.setTimeout(bumpScene, textureSettle);
  };

  const appendLogs = (response: ScriptResponse, reset = false) => {
    const lines = responseLogs(response);
    if (lines.length === 0 && !reset) return;
    if (reset && lines.length === 0 && state.logs.length === 0) return;
    set({ logs: (reset ? lines : [...state.logs, ...lines]).slice(-maxLogs) });
  };

  const view = new ViewHost(
    (bytes) => onViewEvent(bytes),
    (status: ViewStatus) => {
      if (status.status === 'loading') set({ status: 'loading', statusMessage: null, progress: status.progress });
      else set({ status: status.status, statusMessage: status.message, progress: null });
    },
  );
  const layer = new AnnotationLayer({
    raster: options.raster,
    onRaster: (size, rgba) => {
      view.command(setTexture(size, size, rgba), 'texture');
      if (!layer.takeTransient()) textureChanged();
    },
  });
  const labelInput = new LabelInput(view.overlay);
  const callouts = new CalloutOverlay(view.overlay);
  let shapes: SceneShape[] = [];
  let sink: AnnotationSink | null = null;
  /** Writes a finished stroke into the script; false keeps it a session annotation. */
  const strokeToCode = (stroke: Stroke) => sink?.({ kind: 'add', lines: strokeCode(stroke) }) ?? false;
  const script = new ScriptClient({ spawn: options.spawnScript ?? spawnScriptWorker, timeout: options.timeout ?? scriptTimeout });

  let dark: boolean | null = null;
  /** Bumped by every load, so answers meant for an older script are dropped. */
  let generation = 0;
  let loaded = false;
  let loading = false;
  let source: string | null = null;
  /** The newest text handed to setSource, loaded or not. */
  let requested: string | null = null;
  let pendingSource: string | null = null;
  let files: ProjectFile[] = [];
  let wantTime: number | null = null;
  let evaluating = false;
  let raf = 0;
  let lastTick = 0;
  /** When playback last asked for a frame, and how far apart it asks (see `maxFrameRate`). */
  let lastFrameAt = 0;
  let frameInterval = 1000 / maxFrameRate(false);
  watchBattery((onBattery) => (frameInterval = 1000 / maxFrameRate(onBattery)));
  /** A frame waits for the view to show the one before (see `ViewHost.backlogged`). */
  let awaitingView = false;
  /** Where the playing clock stops until `hold(null)`; see `Engine.hold`. */
  let holdAt: number | null = null;
  /** Set by embeds; null lets the script's `looping` decide. */
  let loopOverride: boolean | null = null;
  const looping = (info: ScriptInfo) => loopOverride ?? info.looping;

  /** Parameter values set on the page, by name; `state.params` is what they give the loaded script. */
  let paramsSet: ParamValues = {};
  let paramTimer = 0;
  const applyParams = () => {
    const params = resolveParams(state.info?.params ?? [], paramsSet);
    if (sameParams(params, state.params)) return;
    set({ params, sceneRevision: state.sceneRevision + 1 });
    if (!loaded) return;
    requestFrame(state.time);
    clearTimeout(paramTimer);
    paramTimer = window.setTimeout(() => void requestSamples(), paramSettle);
  };

  /** Set when the stage itself failed; good frames from the restarted worker keep the message up. */
  let stageFailed = false;

  const report = (problem: ScriptProblem) => set({ problem });

  /** A request got no answer: the worker either crashed, timed out, or never started. */
  const onFailure = (error: unknown, call: ScriptCall) => {
    if (!(error instanceof ScriptFailure)) throw error;
    if (error.message === 'cancelled') return;
    report({ message: error.message, line: null });
    stageFailed = true;
    if (!error.restarted) return;
    pause();
    reloadAfterRestart(call);
  };

  /**
   * The fresh worker has no script. Reload it unless loading is what hung,
   * so the scrubber works again for the times that do return.
   */
  const reloadAfterRestart = (call: ScriptCall) => {
    loaded = false;
    if (call.kind !== 'load' && source !== null && pendingSource === null) {
      pendingSource = source;
      void loadNext(false);
    }
  };

  const pumpFrame = async () => {
    if (evaluating || loading || !loaded || wantTime === null) return;
    // Rendering a frame the view cannot show yet wastes the GPU; the newest
    // time is asked for once it can.
    if (view.backlogged) {
      if (!awaitingView) {
        awaitingView = true;
        view.onDrain(() => {
          awaitingView = false;
          void pumpFrame();
        });
      }
      return;
    }
    const call: ScriptCall = { kind: 'evaluate', time: wantTime, params: state.params };
    const ofGeneration = generation;
    wantTime = null;
    evaluating = true;
    const started = performance.now();
    try {
      const { bytes, response } = await script.request(call);
      if (ofGeneration !== generation) return;
      appendLogs(response);
      const problem = responseError(response);
      if (problem) {
        report(problem);
        return;
      }
      view.frame(bytes);
      const scene = decodeFrame(response);
      layer.setScriptLabels(scene.labels);
      layer.setScriptStrokes(scene.strokes);
      callouts.setCallouts(scene.callouts);
      shapes = scene.shapes;
      const stats = scene.stats;
      const frameTime = performance.now() - started;
      const orbit = scene.orbit;
      set(stageFailed ? { frame: stats, frameTime, orbit } : { frame: stats, frameTime, orbit, problem: null });
    } catch (error) {
      onFailure(error, call);
    } finally {
      evaluating = false;
      void pumpFrame();
    }
  };

  /** Asks for the frame at `time`; a newer time replaces one not yet sent. */
  /** The time of the newest frame asked for. */
  let requestedTime: number | null = null;
  const requestFrame = (time: number) => {
    wantTime = time;
    requestedTime = time;
    void pumpFrame();
  };

  const requestSamples = async () => {
    const call: ScriptCall = { kind: 'sample', samples: timelineSamples, params: state.params };
    const ofGeneration = generation;
    try {
      const { response } = await script.request(call);
      if (ofGeneration !== generation) return;
      appendLogs(response);
      const problem = responseError(response);
      if (problem) report(problem);
      else set({ samples: decodeSamples(response) });
    } catch (error) {
      onFailure(error, call);
    }
  };

  const loadNext = async (evaluate = true) => {
    if (loading || pendingSource === null) return;
    const call: ScriptCall = { kind: 'load', source: pendingSource, files };
    pendingSource = null;
    loading = true;
    loaded = false;
    const ofGeneration = ++generation;
    try {
      const { response } = await script.request(call);
      appendLogs(response, evaluate);
      const problem = responseError(response);
      if (problem) {
        report(problem);
        return;
      }
      const reloaded = source === call.source;
      source = call.source;
      loaded = true;
      const info = decodeInfo(response);
      const time = Math.min(Math.max(state.time, 0), info.duration);
      // Reloading the same source after a worker restart changes nothing a still shows.
      const params = resolveParams(info.params, paramsSet);
      set({ info, time, params, ...(reloaded && !evaluate ? {} : { sceneRevision: state.sceneRevision + 1 }) });
      if (!evaluate || ofGeneration !== generation || pendingSource !== null) return;
      requestFrame(time);
      void requestSamples();
    } catch (error) {
      onFailure(error, call);
    } finally {
      loading = false;
      wake();
      if (pendingSource !== null) void loadNext();
      else void pumpFrame();
    }
  };

  const tick = (now: number) => {
    const info = state.info;
    if (!info || info.duration <= 0) {
      pause();
      return;
    }
    const dt = Math.min((now - lastTick) / 1000, maxTickStep);
    lastTick = now;
    if (holdAt !== null && state.time + dt >= holdAt) {
      const time = Math.max(state.time, Math.min(holdAt, info.duration));
      if (!state.held) requestFrame(time);
      set({ time, held: true });
      if (state.playing) raf = requestAnimationFrame(tick);
      return;
    }
    let time = state.time + dt;
    if (time >= info.duration) {
      if (!looping(info)) {
        set({ time: info.duration });
        requestFrame(info.duration);
        pause();
        return;
      }
      time %= info.duration;
    }
    set({ time, held: false });
    // Faster displays tick more often than scenes need frames.
    if (now - lastFrameAt >= frameInterval - 1) {
      lastFrameAt = now;
      requestFrame(time);
    }
    // A listener may have paused on this tick (the reader's "Pause at questions").
    if (state.playing) raf = requestAnimationFrame(tick);
  };

  function pause() {
    cancelAnimationFrame(raf);
    // The last ticks may have skipped their frames; show where the clock stopped.
    if (state.playing && requestedTime !== state.time) requestFrame(state.time);
    holdAt = null;
    set({ playing: false, held: false });
  }

  const onHover = (pick: PickEvent) => {
    const details = describeHover(pick, view.pointer, shapes, layer.getScriptLabels(), callouts.getCallouts());
    callouts.showTooltip(details?.tooltip ?? null);
    layer.highlightScriptLabel(details?.label ?? null);
    callouts.highlight(details?.callout ?? null);
  };

  const onPick = (pick: PickEvent) => {
    if (pick.phase === 'hover') {
      onHover(pick);
      return;
    }
    callouts.showTooltip(null);
    if (state.tool === 'draw') {
      if (pick.phase === 'down' && pick.uv) {
        stroking = true;
        layer.beginStroke(pick.uv, state.pen);
      } else if (pick.phase === 'move') layer.extendStroke(pick.uv);
      else if (pick.phase === 'up') {
        if (pick.uv) layer.extendStroke(pick.uv);
        layer.endStroke(strokeToCode);
        stroking = false;
        textureChanged();
      }
    } else if (state.tool === 'text' && pick.phase === 'down' && pick.position) {
      sink?.({ kind: 'add', lines: [calloutCode(pick.position, state.pen.color)], select: calloutPlaceholder });
    } else if (state.tool === 'label' && pick.phase === 'down' && pick.uv) {
      const at = pick.uv;
      const color = state.pen.color;
      labelInput.open(view.lastPointer.x, view.lastPointer.y, (text) => {
        const inScript = sink?.({ kind: 'add', lines: [labelCode(at.u, at.v, text, color)] }) ?? false;
        layer.addLabel(at, text, color, inScript);
      });
    }
  };

  const stills = new StillWaiters();
  let viewStarted = false;

  function onViewEvent(bytes: Uint8Array) {
    const event = decodeViewEvent(bytes);
    if (event?.kind === 'ready') set({ status: 'ready', statusMessage: null, progress: null, adapter: event.adapter });
    else if (event?.kind === 'pick') onPick(event.pick);
    else if (event?.kind === 'camera') set({ camera: event.pose });
    else if (event?.kind === 'moved') callouts.setCamera({ pose: event.pose, fov: event.fov, orthographic: event.orthographic });
    else if (event?.kind === 'still') stills.receive(event.still);
  }

  /**
   * Stills asked for while the view starts or a script loads wait for them
   * instead of failing, so figures typeset at page load still render.
   */
  const whenRenderable = async () => {
    for (;;) {
      if (state.status === 'unsupported' || state.status === 'failed') {
        throw new Error(state.statusMessage ?? 'WebGPU is not available, so views cannot be rendered.');
      }
      const scriptBusy = loading || pendingSource !== null;
      if (state.status === 'ready' && !scriptBusy) {
        if (!loaded) throw new Error('No script is loaded, so the view cannot be rendered.');
        return;
      }
      await changed();
    }
  };

  /** The frame at `time` for a still, without touching the playhead or `state`. */
  const stillFrame = async (time: number): Promise<Uint8Array> => {
    for (;;) {
      await whenRenderable();
      const call: ScriptCall = { kind: 'evaluate', time, params: state.params };
      try {
        const { bytes, response } = await script.request(call);
        const problem = responseError(response);
        if (problem) {
          const line = problem.line === null ? '' : ` (line ${problem.line})`;
          throw new Error(`The script failed at t = ${time.toFixed(3)} s${line}: ${problem.message}`);
        }
        return bytes;
      } catch (error) {
        if (!(error instanceof ScriptFailure)) throw error;
        // A new script replaced the queued request: render from that one instead.
        if (error.message === 'cancelled') continue;
        if (error.restarted) reloadAfterRestart(call);
        throw new Error(error.message);
      }
    }
  };

  /** Waits until no script is loading; rejects when none loaded. */
  const whenScriptLoaded = async () => {
    while (loading || pendingSource !== null) await changed();
    if (!loaded) throw new Error(state.problem?.message ?? 'No script is loaded.');
  };

  /** The frame bytes at `time`, without the view, the playhead or `state`. */
  const scriptFrame = async (time: number): Promise<Uint8Array> => {
    for (;;) {
      await whenScriptLoaded();
      const call: ScriptCall = { kind: 'evaluate', time, params: state.params };
      try {
        const { bytes, response } = await script.request(call);
        const problem = responseError(response);
        if (problem) throw new Error(problem.message);
        return bytes;
      } catch (error) {
        if (!(error instanceof ScriptFailure)) throw error;
        if (error.message === 'cancelled') continue;
        if (error.restarted) reloadAfterRestart(call);
        throw new Error(error.message);
      }
    }
  };

  const renderOne = async (spec: ViewSpec, options: StillOptions): Promise<StillImage> => {
    const width = Math.max(1, Math.round(options.width));
    const height = Math.max(1, Math.round(options.height));
    const frame = await stillFrame(spec.time);
    // The view may have failed while the script ran.
    await whenRenderable();
    const { id, answer } = stills.next();
    view.command(renderStillCommand(id, frame, spec.camera, width, height), `still-${id}`);
    const still = await answer;
    if (!still) throw new Error('The 3D view did not answer in time.');
    if (still.rgba.length !== still.width * still.height * 4 || still.rgba.length === 0) {
      throw new Error('The 3D view could not render this view.');
    }
    return still;
  };

  /** Stills are served one at a time, in the order they were asked for. */
  let stillQueue: Promise<unknown> = Promise.resolve();
  const queueStill = <T>(render: () => Promise<T>): Promise<T> => {
    const still = stillQueue.then(render);
    stillQueue = still.catch(() => undefined);
    return still;
  };

  const engine: Engine = {
    getState: () => state,
    subscribe(listener) {
      listeners.add(listener);
      return () => listeners.delete(listener);
    },
    mount: (host) => view.mount(host),
    setSource(lua) {
      stageFailed = false;
      requested = lua;
      pendingSource = lua;
      // Requests for the old script that have not been sent are pointless now.
      script.cancelQueued((call) => call.kind !== 'export');
      void loadNext();
    },
    seek(time) {
      const duration = state.info?.duration;
      const clamped = Math.max(0, duration === undefined ? time : Math.min(time, duration));
      holdAt = null;
      set({ time: clamped, held: false });
      requestFrame(clamped);
    },
    hold(at) {
      holdAt = at;
      if (at === null || at > state.time) set({ held: false });
    },
    play() {
      const info = state.info;
      if (state.playing || !info || info.duration <= 0) return;
      if (!looping(info) && state.time >= info.duration) set({ time: 0 });
      lastTick = performance.now();
      raf = requestAnimationFrame(tick);
      set({ playing: true });
    },
    pause,
    setLoop(loop) {
      loopOverride = loop;
    },
    setTool(tool) {
      if (tool !== 'label') labelInput.close();
      if (tool !== 'draw') layer.endStroke(strokeToCode);
      view.command(setTool(tool), 'tool');
      set({ tool });
    },
    setPen(pen: Partial<Pen>) {
      const next = { ...state.pen, ...pen };
      if (next.color !== state.pen.color || next.width !== state.pen.width) set({ pen: next });
    },
    clearAnnotations() {
      layer.clear();
      sink?.({ kind: 'clear' });
    },
    resetCamera: () => view.command(resetCamera(), 'camera'),
    setCameraView: (preset, smooth = true) => view.command(resetCamera(preset, !smooth), 'camera'),
    setCamera(pose, smooth) {
      view.command(setCamera(pose, smooth), 'camera');
      // Moves made in a row build on this pose, not on the last settled one.
      set({ camera: pose });
    },
    setAnnotationSink(next) {
      sink = next;
    },
    setDark(next) {
      if (next === dark) return;
      if (dark !== null) bumpScene();
      dark = next;
      const palette = next ? palettes.dark : palettes.light;
      view.command(setTheme(next, palette.background, palette.comment, palette.cyan), 'theme');
      layer.setDark(next);
    },
    async exportObj(): Promise<ObjExport> {
      if (!loaded) throw new Error('No script is loaded.');
      const { response } = await script.request({ kind: 'export', time: state.time, params: state.params });
      const problem = responseError(response);
      if (problem) throw new Error(problem.message);
      return decodeObj(response);
    },
    captureView: () => (state.camera ? { time: state.time, camera: state.camera } : null),
    keyframedCamera: (time) => cameraAt(state.info?.camera ?? [], time),
    showView(spec) {
      pause();
      engine.seek(spec.time);
      view.command(setCamera(spec.camera), 'camera');
    },
    setFiles(next) {
      files = next;
      const narration = next.find((file) => file.path === narrationFile);
      set({ narration: narration ? new TextDecoder().decode(narration.data) : null });
      // Reload so `require` and `pipeline.fs` see the new files. Uses the
      // newest source, which may have failed because a file was missing.
      const reload = pendingSource ?? requested;
      if (reload === null) return;
      pendingSource = reload;
      script.cancelQueued((call) => call.kind !== 'export');
      void loadNext();
    },
    scriptFrame,
    startView() {
      if (viewStarted) return;
      viewStarted = true;
      if (state.status === 'idle') set({ status: 'loading', progress: { stage: 'download', loaded: 0, total: null } });
      void view.start();
    },
    getAnnotations: () => layer.getUser(),
    setAnnotations: (annotations) => layer.setUser(annotations),
    subscribeAnnotations: (listener) => layer.subscribe(listener),
    exportPng(options) {
      const spec = engine.captureView();
      if (!spec) return Promise.reject(new Error('The 3D view is not ready yet.'));
      return engine.renderStill(spec, options);
    },
    renderStill: (spec, options) =>
      queueStill(async () => {
        const still = await renderOne(spec, options);
        return encodePng(still.width, still.height, still.rgba);
      }),
    renderStillPixels: (spec, options) =>
      queueStill(async () => {
        const still = await renderOne(spec, options);
        return new ImageData(new Uint8ClampedArray(still.rgba), still.width, still.height);
      }),
    setParam(name, value) {
      paramsSet = { ...paramsSet, [name]: value };
      applyParams();
    },
    setParams(values) {
      paramsSet = { ...values };
      applyParams();
    },
    getParams: () => ({ specs: state.info?.params ?? [], values: state.params }),
  };

  engine.setDark(getColorMode() === 'dark');
  if (!options.deferView) engine.startView();
  return engine;
}
