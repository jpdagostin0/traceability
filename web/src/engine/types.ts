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
}
