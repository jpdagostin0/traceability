// The contract between the UI and the pipeline engine (script worker + Bevy view).

export type EngineStatus = 'loading' | 'ready' | 'unsupported' | 'failed';

export type Easing = 'linear' | 'step' | 'smooth' | 'in' | 'out';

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

export interface ScriptInfo {
  title: string;
  /** Timeline length in seconds. */
  duration: number;
  fps: number;
  looping: boolean;
  tracks: Track[];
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

export interface ScriptProblem {
  message: string;
  /** 1-based line in the script, when known. */
  line: number | null;
}

export type Tool = 'orbit' | 'draw' | 'label';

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

export interface StillOptions {
  /** Pixels. */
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

/** What the user drew on the model. Lives for the page session only. */
export interface Annotations {
  strokes: Stroke[];
  labels: UserLabel[];
}

export interface EngineState {
  status: EngineStatus;
  /** Why the engine is `unsupported` or `failed`. */
  statusMessage: string | null;
  /** WebGPU adapter name once the view is up. */
  adapter: string | null;
  /** Null until a script has loaded successfully. */
  info: ScriptInfo | null;
  time: number;
  playing: boolean;
  frame: FrameStats | null;
  samples: TimelineSamples | null;
  /** The last script error, cleared by the next successful evaluation. */
  problem: ScriptProblem | null;
  /** Output of `print`, most recent last. */
  logs: string[];
  tool: Tool;
  pen: Pen;
  /** The interactive camera, once the view has reported it. */
  camera: CameraPose | null;
  /**
   * Bumped whenever a still of the same `ViewSpec` could look different: a new
   * script loaded, the annotation texture or the theme changed. Cached stills
   * from an older revision are stale.
   */
  sceneRevision: number;
}

export interface ObjExport {
  name: string;
  data: string;
}

export interface Engine {
  getState(): EngineState;
  subscribe(listener: () => void): () => void;

  /** Moves the view canvas into `host`. Returns a function that detaches it. */
  mount(host: HTMLElement): () => void;

  /** Replaces the running script. Errors land in `state.problem`. */
  setSource(lua: string): void;

  seek(time: number): void;
  play(): void;
  pause(): void;

  setTool(tool: Tool): void;
  setPen(pen: Partial<Pen>): void;
  /** Removes the strokes and labels drawn by the user. */
  clearAnnotations(): void;
  resetCamera(): void;

  /** Follows the UI colour mode. */
  setDark(dark: boolean): void;

  /** The scene at the current time as a Wavefront OBJ file. */
  exportObj(): Promise<ObjExport>;

  /** The current time and camera, or null before the view reported a camera. */
  captureView(): ViewSpec | null;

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
   * Gives scripts the project's files (`require`, `pipeline.fs`) and reloads
   * the running script with them.
   */
  setFiles(files: ProjectFile[]): void;

  /** A copy of what the user drew on the model. */
  getAnnotations(): Annotations;
  /** Replaces what the user drew on the model. */
  setAnnotations(annotations: Annotations): void;
  /** Calls `listener` after every finished change to the user's annotations. */
  subscribeAnnotations(listener: () => void): () => void;

  /** The current view (time, camera, annotations) as a PNG of the given size. */
  exportPng(options: StillOptions): Promise<Blob>;
}
