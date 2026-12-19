// The contract between the UI and the pipeline engine (script worker + Bevy view).

/** Whether the 3D view is up; scripts run in every state. `idle`: not started yet (`Engine.startView`). */
export type EngineStatus = 'idle' | 'loading' | 'ready' | 'unsupported' | 'failed';

/** How far the 3D view got in starting, while the status is `loading`. */
export interface ViewProgress {
  /** Downloading the view's wasm, compiling what is left of it, or waiting for the first frame. */
  stage: 'download' | 'compile' | 'gpu';
  /** Bytes of the wasm downloaded so far. */
  loaded: number;
  /** The wasm's size in bytes; null when it is not known. */
  total: number | null;
}

/** How a track moves from one keyframe to the next. */
export type Easing = 'linear' | 'step' | 'smooth' | 'in' | 'out';

/** A track value pinned at a time. */
export interface Keyframe {
  time: number;
  value: number;
  easing: Easing;
}

/** A named scalar the script animates over the timeline. */
export interface Track {
  name: string;
  unit: string;
  keyframes: Keyframe[];
}

/** A camera pose pinned at a time by `t.camera` in `pipeline.conf`. */
export interface CameraKeyframe {
  time: number;
  pose: CameraPose;
}

/** A scene parameter's value: a number (slider), boolean (checkbox) or string (choice). */
export type ParamValue = number | boolean | string;

/** Scene parameter values by name. */
export type ParamValues = Record<string, ParamValue>;

/** A scene parameter declared in `t.params`, as `schema/script.fbs` `Param`. */
export type ParamSpec = { name: string; label: string } & (
  | { kind: 'number'; min: number; max: number; step: number; default: number }
  | { kind: 'boolean'; default: boolean }
  | { kind: 'choice'; choices: string[]; default: string }
);

/** The loaded script's parameters and the values its frames use. */
export interface SceneParams {
  /** In the order the script declares them. */
  specs: ParamSpec[];
  /** One value per spec, by name. */
  values: ParamValues;
}

/** What a loaded script declares about its timeline. */
export interface ScriptInfo {
  title: string;
  /** What the scene shows (`t.description`), the render's text alternative; empty when unset. */
  description: string;
  /** Timeline length in seconds. */
  duration: number;
  fps: number;
  looping: boolean;
  tracks: Track[];
  /** Camera keyframes sorted by time; empty when the script sets none. */
  camera: CameraKeyframe[];
  /** Scene parameters (`t.params`) in declaration order. */
  params: ParamSpec[];
  /** Named sections of the timeline (`t.timeline.sections`) sorted by time; empty when unset. */
  sections: TimelineSection[];
}

/** A named section starting at `time` seconds. */
export interface TimelineSection {
  time: number;
  name: string;
}

/** Measurements of the frame currently on screen. */
export interface FrameStats {
  time: number;
  volume: number;
  area: number;
  vertices: number;
  triangles: number;
  /** Every track evaluated at `time`, by name. */
  values: Record<string, number>;
}

/** The scene measured at evenly spaced times across the timeline. */
export interface TimelineSamples {
  times: Float64Array;
  volumes: Float64Array;
  areas: Float64Array;
}

/** A script error, or a failure of the script stage itself. */
export interface ScriptProblem {
  message: string;
  /** 1-based line in the script, when known. */
  line: number | null;
}

/** What pointer drags on the view do; `text` places a `pl:callout` where the model is clicked. */
export type Tool = 'orbit' | 'draw' | 'label' | 'text';

/** Camera moves: the default view, a refit keeping the angle, or a preset direction. */
export type CameraView = 'reset' | 'fit' | 'front' | 'back' | 'left' | 'right' | 'top' | 'bottom' | 'iso';

/** A label pinned at a UV position by `pl:label`; `$...$` is typeset as TeX. */
export interface SceneLabel {
  u: number;
  v: number;
  text: string;
  color?: string;
}

/** A floating label from `pl:callout` or automatic annotation. */
export interface SceneCallout {
  anchor: [number, number, number];
  /** World offset of the text from the anchor; null for the viewport default. */
  offset: [number, number, number] | null;
  text: string;
  color: string | null;
  auto: boolean;
}

/** A shape the script drew, as listed in the frame. */
export interface SceneShape {
  kind: string;
  name: string;
  firstTriangle: number;
  triangleCount: number;
  dimensions: { name: string; value: number }[];
  min: [number, number, number];
  max: [number, number, number];
  volume: number;
}

/**
 * A change the viewport asks the script to make: add Lua lines to
 * `pipeline.annotate` (selecting `select` in the last one for typing), or
 * remove the strokes, labels and callouts there.
 */
export type AnnotationEdit = { kind: 'add'; lines: string[]; select?: string } | { kind: 'clear' };
/** Applies an `AnnotationEdit` to the script; false when no Lua editor could take it. */
export type AnnotationSink = (edit: AnnotationEdit) => boolean;

/** The colour and width new strokes and labels get. */
export interface Pen {
  /** CSS colour. */
  color: string;
  /** Stroke width in annotation texture pixels. */
  width: number;
}

/** An orbit camera, as in `schema/common.fbs` `CameraPose`. Angles in radians. */
export interface CameraPose {
  focus: [number, number, number];
  yaw: number;
  pitch: number;
  radius: number;
}

/** A moment of the scene as seen from a camera: what a `\pview` figure shows. */
export interface ViewSpec {
  time: number;
  camera: CameraPose;
}

/** The size of a rendered still, in pixels. */
export interface StillOptions {
  width: number;
  height: number;
}

/** A file uploaded to the project, as `schema/common.fbs` `ProjectFile`. */
export interface ProjectFile {
  /** Relative, `/`-separated, no leading slash. */
  path: string;
  data: Uint8Array;
}

/** A freehand stroke in UV space: u, v pairs; a NaN pair lifts the pen. */
export interface Stroke {
  color: string;
  width: number;
  points: number[];
}

/** A label the user placed on the surface; `$...$` is typeset as TeX. */
export interface UserLabel {
  u: number;
  v: number;
  text: string;
  color: string;
}

/**
 * What the user drew on the model outside the script: kept when no Lua
 * editor could take the code, and restored from share links that carry
 * annotations. Lives for the page session only.
 */
export interface Annotations {
  strokes: Stroke[];
  labels: UserLabel[];
}

/** Everything the UI renders from the engine; replaced, never mutated. */
export interface EngineState {
  status: EngineStatus;
  /** Why the engine is `unsupported` or `failed`. */
  statusMessage: string | null;
  /** Where the view's start-up is; null once it is no longer `loading`. */
  progress: ViewProgress | null;
  /** WebGPU adapter name once the view is up. */
  adapter: string | null;
  /** Null until a script has loaded successfully. */
  info: ScriptInfo | null;
  time: number;
  playing: boolean;
  frame: FrameStats | null;
  samples: TimelineSamples | null;
  /**
   * The last script error, cleared by the next successful evaluation. A
   * failure of the script stage stays until the next `setSource`.
   */
  problem: ScriptProblem | null;
  /** Output of `print`, most recent last. */
  logs: string[];
  tool: Tool;
  pen: Pen;
  /**
   * The interactive camera, once the view has reported it, or the pose the
   * engine moved it to along the script's camera keyframes.
   */
  camera: CameraPose | null;
  /** Whether the frame on screen lets the camera turn (`t.view.orbit`); pan and zoom always work. */
  orbit: boolean;
  /** Milliseconds the script took for the last frame on screen. */
  frameTime: number | null;
  /**
   * Bumped whenever a still of the same `ViewSpec` could look different: a new
   * script loaded, the annotation texture or the theme changed. Cached stills
   * from an older revision are stale.
   */
  sceneRevision: number;
  /**
   * The value of each of `info.params` frames are evaluated with: set by
   * `setParam`/`setParams`, else the default. Empty until a script loaded.
   */
  params: ParamValues;
  /**
   * While playing: the clock stands still at `time`, at the point given to
   * `hold`. Cleared by `seek`, `pause` and `hold(null)`.
   */
  held: boolean;
  /** The text of the project's `narration.vtt`, or null without one. */
  narration: string | null;
}

/** A Wavefront OBJ file ready to download. */
export interface ObjExport {
  name: string;
  data: string;
}

/** The pipeline engine as the UI sees it: a store of `EngineState` plus commands. */
export interface Engine {
  getState(): EngineState;
  /** Calls `listener` after every state change; returns the unsubscribe function. */
  subscribe(listener: () => void): () => void;

  /** Moves the view canvas into `host`. Returns a function that detaches it. */
  mount(host: HTMLElement): () => void;

  /** Replaces the running script. Errors land in `state.problem`. */
  setSource(lua: string): void;

  seek(time: number): void;
  play(): void;
  pause(): void;
  /**
   * Stops the playing clock when it reaches `at` (at once when it is already
   * past it) and keeps `playing` true with `held` set, until `hold(null)`,
   * `seek` or `pause`. The narration holds the scene while its voice runs
   * past a cue.
   */
  hold(at: number | null): void;
  /** Whether playback wraps at the end: `null` follows the script's `looping`. */
  setLoop(loop: boolean | null): void;

  setTool(tool: Tool): void;
  setPen(pen: Partial<Pen>): void;
  /** Removes the strokes and labels drawn by the user, including those written into the script. */
  clearAnnotations(): void;
  resetCamera(): void;
  /** Moves the camera to a preset view, easing there unless `smooth` is false. */
  setCameraView(view: CameraView, smooth?: boolean): void;
  /** Moves the camera to `pose`, easing there with `smooth`, else at once. */
  setCamera(pose: CameraPose, smooth: boolean): void;
  /**
   * Where finished strokes and labels go as Lua code. Without a sink, or
   * when it returns false, they stay session annotations.
   */
  setAnnotationSink(sink: AnnotationSink | null): void;

  /** Follows the UI colour mode. */
  setDark(dark: boolean): void;

  /** The scene at the current time as a Wavefront OBJ file. */
  exportObj(): Promise<ObjExport>;

  /** The current time and camera, or null before the view reported a camera. */
  captureView(): ViewSpec | null;

  /** The camera the script's keyframes give at `time`; null when it sets none. */
  keyframedCamera(time: number): CameraPose | null;

  /** Seeks to `spec.time` (pausing playback) and moves the camera to `spec.camera`. */
  showView(spec: ViewSpec): void;

  /**
   * Renders the scene at `spec` off screen as a PNG, leaving the interactive
   * view, the playhead and `state` untouched. Requests are served one at a
   * time in order. Rejects when the script fails at that time or WebGPU is
   * unavailable.
   */
  renderStill(spec: ViewSpec, options: StillOptions): Promise<Blob>;

  /**
   * `renderStill` without the PNG: the RGBA pixels as the view read them
   * back, for callers rendering many frames (video export). Shares the queue
   * with `renderStill`.
   */
  renderStillPixels(spec: ViewSpec, options: StillOptions): Promise<ImageData>;

  /**
   * Gives scripts the project's files (`require`, `pipeline.fs`) and reloads
   * the running script with them.
   */
  setFiles(files: ProjectFile[]): void;

  /**
   * The script's `Frame` at `time` as `ScriptResponse` bytes, for drawing it
   * without the view (posters). Waits for a loading script; rejects on a
   * script error. Leaves the playhead and `state` alone.
   */
  scriptFrame(time: number): Promise<Uint8Array>;

  /** Starts the view of an engine created with `deferView`; a no-op once started. */
  startView(): void;

  /** A copy of what the user drew on the model. */
  getAnnotations(): Annotations;
  /** Replaces what the user drew on the model. */
  setAnnotations(annotations: Annotations): void;
  /** Calls `listener` after every finished change to the user's annotations. */
  subscribeAnnotations(listener: () => void): () => void;

  /** The current view (time, camera, annotations) as a PNG of the given size. */
  exportPng(options: StillOptions): Promise<Blob>;

  /**
   * Sets a scene parameter and evaluates the frame again, without reloading
   * the script. Numbers are clamped and snapped to the step; a value of the
   * wrong kind, or for a name the script does not declare, is kept for later
   * loads but leaves the frame alone. The change shows in `state.params`.
   */
  setParam(name: string, value: ParamValue): void;
  /** Replaces every value set with `setParam` (`{}` puts back the defaults). */
  setParams(values: ParamValues): void;
  /** The loaded script's parameters and current values; changes come through `subscribe`. */
  getParams(): SceneParams;
}
