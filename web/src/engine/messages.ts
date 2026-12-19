// FlatBuffer encoding of the messages the engine sends, and decoding of the
// ones it receives, into the plain objects of ./types.
import * as flatbuffers from 'flatbuffers';
import {
  CameraChanged,
  CameraMoved,
  CameraPose as WireCameraPose,
  ColorT,
  Easing as WireEasing,
  EvaluateT,
  ExportObjT,
  Frame,
  LoadScriptT,
  ObjFile,
  Param as WireParam,
  ParamKind as WireParamKind,
  ParamValue as WireParamValue,
  ParamValueT,
  ProjectFileT,
  Pick,
  PickPhase,
  RenderStill,
  ResetCamera,
  SampleTimelineT,
  ScriptError,
  ScriptInfo as WireScriptInfo,
  ScriptRequestBody,
  ScriptRequestT,
  ScriptResponse,
  ScriptResponseBody,
  SetCamera,
  SetTexture,
  SetThemeT,
  SetToolT,
  Still,
  TimelineSamples as WireTimelineSamples,
  Tool as WireTool,
  ViewCommand,
  ViewCommandBody,
  ViewCommandT,
  ViewEvent,
  ViewEventBody,
  ViewReady,
  Vec2,
} from '../proto/pipeline';
import type {
  CameraKeyframe,
  CameraPose,
  CameraView,
  Easing,
  FrameStats,
  ObjExport,
  ParamSpec,
  ParamValue,
  ParamValues,
  ProjectFile,
  SceneCallout,
  SceneLabel,
  SceneShape,
  ScriptInfo,
  ScriptProblem,
  Stroke,
  TimelineSamples,
  Tool,
} from './types';

/** The body of a `ScriptRequest`, without its id. */
export type ScriptCall =
  | { kind: 'load'; source: string; files: ProjectFile[] }
  | { kind: 'evaluate'; time: number; params: ParamValues }
  | { kind: 'sample'; samples: number; params: ParamValues }
  | { kind: 'export'; time: number; params: ParamValues };

/** `ParamValue` tables for `values`; the kind follows each value's type. */
export function paramValues(values: ParamValues): ParamValueT[] {
  return Object.entries(values).map(([name, value]) => {
    if (typeof value === 'boolean') return new ParamValueT(name, WireParamKind.Boolean, 0, value);
    if (typeof value === 'string') return new ParamValueT(name, WireParamKind.Choice, 0, false, value);
    return new ParamValueT(name, WireParamKind.Number, value);
  });
}

/** The value a `ParamValue` table holds, by its kind. */
export function decodeParamValue(value: WireParamValue): ParamValue {
  switch (value.kind()) {
    case WireParamKind.Boolean:
      return value.flag();
    case WireParamKind.Choice:
      return value.choice() ?? '';
    default:
      return value.number();
  }
}

/** A `ScriptRequest` with the given id, ready to post to the worker. */
export function encodeRequest(id: number, call: ScriptCall): Uint8Array {
  const request = (() => {
    switch (call.kind) {
      case 'load':
        return new ScriptRequestT(
          id,
          ScriptRequestBody.LoadScript,
          // The generated vector writer takes a Uint8Array as well as number[].
          new LoadScriptT(call.source, call.files.map((file) => new ProjectFileT(file.path, file.data as unknown as number[]))),
        );
      case 'evaluate':
        return new ScriptRequestT(id, ScriptRequestBody.Evaluate, new EvaluateT(call.time, paramValues(call.params)));
      case 'sample':
        return new ScriptRequestT(id, ScriptRequestBody.SampleTimeline, new SampleTimelineT(call.samples, paramValues(call.params)));
      case 'export':
        return new ScriptRequestT(id, ScriptRequestBody.ExportObj, new ExportObjT(call.time, paramValues(call.params)));
    }
  })();
  const builder = new flatbuffers.Builder(call.kind === 'load' ? 1024 + call.files.reduce((n, f) => n + f.data.length, 0) : 256);
  builder.finish(request.pack(builder));
  return builder.asUint8Array();
}

/** Reads a `ScriptResponse` in place, without copying. */
export function readResponse(bytes: Uint8Array): ScriptResponse {
  return ScriptResponse.getRootAsScriptResponse(new flatbuffers.ByteBuffer(bytes));
}

/** The `print` output that came with a response. */
export function responseLogs(response: ScriptResponse): string[] {
  return Array.from({ length: response.logsLength() }, (_, i) => response.logs(i));
}

/** The script error a response carries, or null when it carries a result. */
export function responseError(response: ScriptResponse): ScriptProblem | null {
  if (response.bodyType() !== ScriptResponseBody.ScriptError) return null;
  const error = response.body(new ScriptError()) as ScriptError;
  const line = error.line();
  return { message: error.message(), line: line > 0 ? line : null };
}

const easings: Record<WireEasing, Easing> = {
  [WireEasing.Linear]: 'linear',
  [WireEasing.Step]: 'step',
  [WireEasing.Smooth]: 'smooth',
  [WireEasing.EaseIn]: 'in',
  [WireEasing.EaseOut]: 'out',
};

/** The `ScriptInfo` answer to a `LoadScript`. */
export function decodeInfo(response: ScriptResponse): ScriptInfo {
  const info = response.body(new WireScriptInfo()) as WireScriptInfo;
  const tracks = Array.from({ length: info.tracksLength() }, (_, i) => {
    const track = info.tracks(i)!;
    return {
      name: track.name(),
      unit: track.unit() ?? '',
      keyframes: Array.from({ length: track.keyframesLength() }, (_, k) => {
        const keyframe = track.keyframes(k)!;
        return {
          time: keyframe.time(),
          value: keyframe.value(),
          easing: easings[keyframe.easing()] ?? 'linear',
        };
      }),
    };
  });
  const camera = Array.from({ length: info.cameraLength() }, (_, i) => {
    const key = info.camera(i)!;
    const pose = key.pose();
    return { time: key.time(), pose: pose ? decodePose(pose) : null };
  }).filter((key): key is CameraKeyframe => key.pose !== null);
  return {
    title: info.title() ?? 'Untitled',
    description: info.description() ?? '',
    duration: info.duration(),
    fps: info.fps(),
    looping: info.looping(),
    tracks,
    camera,
    params: Array.from({ length: info.paramsLength() }, (_, i) => decodeParam(info.params(i)!)),
    sections: Array.from({ length: info.sectionsLength() }, (_, i) => {
      const section = info.sections(i)!;
      return { time: section.time(), name: section.name() };
    }),
  };
}

function decodeParam(param: WireParam): ParamSpec {
  const name = param.name();
  const label = param.label() ?? name;
  const value = decodeParamValue(param.default_()!);
  switch (param.kind()) {
    case WireParamKind.Boolean:
      return { name, label, kind: 'boolean', default: value === true };
    case WireParamKind.Choice: {
      const choices = Array.from({ length: param.choicesLength() }, (_, i) => param.choices(i));
      return { name, label, kind: 'choice', choices, default: String(value) };
    }
    default:
      return { name, label, kind: 'number', min: param.min(), max: param.max(), step: param.step(), default: Number(value) };
  }
}

/** What a frame shows besides the mesh. */
export interface FrameScene {
  stats: FrameStats;
  labels: SceneLabel[];
  strokes: Stroke[];
  callouts: SceneCallout[];
  shapes: SceneShape[];
  /** `t.view.orbit`: whether the camera may turn. */
  orbit: boolean;
}

/** Stroke colour when the script gave none. */
const defaultStrokeColor = '#f92672';

type Vec3Like = { x(): number; y(): number; z(): number } | null;
const triple = (v: Vec3Like): [number, number, number] => [v?.x() ?? 0, v?.y() ?? 0, v?.z() ?? 0];

/** The `Frame` answer to an `Evaluate`. */
export function decodeFrame(response: ScriptResponse): FrameScene {
  const frame = response.body(new Frame()) as Frame;
  const mesh = frame.mesh();
  const values: Record<string, number> = {};
  for (let i = 0; i < frame.valuesLength(); i++) {
    const value = frame.values(i)!;
    values[value.name()] = value.value();
  }
  const labels = Array.from({ length: frame.labelsLength() }, (_, i) => {
    const label = frame.labels(i)!;
    const color = label.color();
    return color ? { u: label.u(), v: label.v(), text: label.text(), color } : { u: label.u(), v: label.v(), text: label.text() };
  });
  const strokes = Array.from({ length: frame.strokesLength() }, (_, i) => {
    const stroke = frame.strokes(i)!;
    return { color: stroke.color() ?? defaultStrokeColor, width: stroke.width(), points: Array.from(stroke.pointsArray() ?? []) };
  });
  const callouts = Array.from({ length: frame.calloutsLength() }, (_, i): SceneCallout => {
    const callout = frame.callouts(i)!;
    const offset = callout.offset();
    return {
      anchor: triple(callout.anchor()),
      offset: offset ? triple(offset) : null,
      text: callout.text(),
      color: callout.color(),
      auto: callout.auto(),
    };
  });
  const shapes = Array.from({ length: frame.shapesLength() }, (_, i): SceneShape => {
    const shape = frame.shapes(i)!;
    return {
      kind: shape.kind(),
      name: shape.name(),
      firstTriangle: shape.firstTriangle(),
      triangleCount: shape.triangleCount(),
      dimensions: Array.from({ length: shape.dimensionsLength() }, (_, k) => {
        const dimension = shape.dimensions(k)!;
        return { name: dimension.name(), value: dimension.value() };
      }),
      min: triple(shape.min()),
      max: triple(shape.max()),
      volume: shape.volume(),
    };
  });
  return {
    stats: {
      time: frame.time(),
      volume: frame.volume(),
      area: frame.area(),
      vertices: mesh?.positionsLength() ?? 0,
      triangles: Math.floor((mesh?.indicesLength() ?? 0) / 3),
      values,
    },
    labels,
    strokes,
    callouts,
    shapes,
    orbit: frame.view()?.orbit() ?? true,
  };
}

/** The `TimelineSamples` answer to a `SampleTimeline`. */
export function decodeSamples(response: ScriptResponse): TimelineSamples {
  const samples = response.body(new WireTimelineSamples()) as WireTimelineSamples;
  // Copies, so the arrays do not keep the whole response buffer alive.
  return {
    times: new Float64Array(samples.timesArray() ?? []),
    volumes: new Float64Array(samples.volumesArray() ?? []),
    areas: new Float64Array(samples.areasArray() ?? []),
  };
}

/** The `ObjFile` answer to an `ExportObj`. */
export function decodeObj(response: ScriptResponse): ObjExport {
  const obj = response.body(new ObjFile()) as ObjFile;
  return { name: obj.name() ?? 'model.obj', data: obj.data() ?? '' };
}

function command(bodyType: ViewCommandBody, body: ViewCommandT['body']): Uint8Array {
  const builder = new flatbuffers.Builder(64);
  builder.finish(new ViewCommandT(bodyType, body).pack(builder));
  return builder.asUint8Array();
}

/** `SetTexture` built by hand: the object API would copy the pixels one by one. */
export function setTexture(width: number, height: number, rgba: Uint8Array | Uint8ClampedArray): Uint8Array {
  const builder = new flatbuffers.Builder(rgba.length + 128);
  const pixels = builder.createByteVector(new Uint8Array(rgba.buffer, rgba.byteOffset, rgba.byteLength));
  const body = SetTexture.createSetTexture(builder, width, height, pixels);
  builder.finish(ViewCommand.createViewCommand(builder, ViewCommandBody.SetTexture, body));
  return builder.asUint8Array();
}

/** Parses `#rrggbb` into sRGB components between 0 and 1. */
function color(css: string, alpha = 1): ColorT {
  const hex = Number.parseInt(css.replace('#', ''), 16);
  return new ColorT(((hex >> 16) & 255) / 255, ((hex >> 8) & 255) / 255, (hex & 255) / 255, alpha);
}

/** `SetTheme`: the colour mode and the view's background, grid and accent colours. */
export function setTheme(dark: boolean, background: string, grid: string, accent: string): Uint8Array {
  return command(ViewCommandBody.SetTheme, new SetThemeT(dark, color(background), color(grid), color(accent)));
}

// Placing a text callout picks points like placing a label does.
const tools: Record<Tool, WireTool> = { orbit: WireTool.Orbit, draw: WireTool.Draw, label: WireTool.Label, text: WireTool.Label };

/** `SetTool`: what pointer drags on the view do. */
export function setTool(tool: Tool): Uint8Array {
  return command(ViewCommandBody.SetTool, new SetToolT(tools[tool]));
}

/** Yaw and pitch of each preset view, in radians (yaw 0 looks along -z). */
const viewAngles: Partial<Record<CameraView, [number, number]>> = {
  front: [0, 0],
  back: [Math.PI, 0],
  right: [Math.PI / 2, 0],
  left: [-Math.PI / 2, 0],
  top: [0, Math.PI / 2],
  bottom: [0, -Math.PI / 2],
  iso: [Math.PI / 4, Math.atan(Math.SQRT1_2)],
};

/** `ResetCamera`: the default view, a refit (`fit`) or a preset direction; `instant` skips the easing. */
export function resetCamera(view: CameraView = 'reset', instant = false): Uint8Array {
  const angles = viewAngles[view];
  const builder = new flatbuffers.Builder(64);
  ResetCamera.startResetCamera(builder);
  // Structs are written inline, while the table is open.
  if (angles) ResetCamera.addAngles(builder, Vec2.createVec2(builder, angles[0], angles[1]));
  ResetCamera.addKeepAngles(builder, view === 'fit');
  ResetCamera.addInstant(builder, instant);
  const body = ResetCamera.endResetCamera(builder);
  builder.finish(ViewCommand.createViewCommand(builder, ViewCommandBody.ResetCamera, body));
  return builder.asUint8Array();
}

function createPose(builder: flatbuffers.Builder, pose: CameraPose): flatbuffers.Offset {
  const [x, y, z] = pose.focus;
  return WireCameraPose.createCameraPose(builder, x, y, z, pose.yaw, pose.pitch, pose.radius);
}

/** `SetCamera`: moves the interactive camera to `pose`, at once or easing there with `smooth`. */
export function setCamera(pose: CameraPose, smooth = false): Uint8Array {
  const builder = new flatbuffers.Builder(64);
  SetCamera.startSetCamera(builder);
  SetCamera.addPose(builder, createPose(builder, pose));
  SetCamera.addSmooth(builder, smooth);
  const body = SetCamera.endSetCamera(builder);
  builder.finish(ViewCommand.createViewCommand(builder, ViewCommandBody.SetCamera, body));
  return builder.asUint8Array();
}

/** `RenderStill` around a `ScriptResponse` buffer holding a `Frame`, copied as is. */
export function renderStill(id: number, frame: Uint8Array, pose: CameraPose, width: number, height: number): Uint8Array {
  const builder = new flatbuffers.Builder(frame.length + 128);
  const bytes = builder.createByteVector(frame);
  RenderStill.startRenderStill(builder);
  RenderStill.addId(builder, id);
  RenderStill.addFrame(builder, bytes);
  // Structs are written inline, so the pose goes in while the table is open.
  RenderStill.addCamera(builder, createPose(builder, pose));
  RenderStill.addWidth(builder, width);
  RenderStill.addHeight(builder, height);
  const body = RenderStill.endRenderStill(builder);
  builder.finish(ViewCommand.createViewCommand(builder, ViewCommandBody.RenderStill, body));
  return builder.asUint8Array();
}

/** A pointer ray tested against the model, in annotation (UV) space. */
export interface PickEvent {
  phase: 'down' | 'move' | 'up' | 'hover';
  /** Null when the ray missed the model. */
  uv: { u: number; v: number } | null;
  /** World position of the hit. */
  position: [number, number, number] | null;
  /** Triangle hit in the frame mesh, -1 when none. */
  triangle: number;
}

/** The answer to `RenderStill`: RGBA8 sRGB rows, top row first; empty when the render failed. */
export interface StillImage {
  id: number;
  width: number;
  height: number;
  rgba: Uint8Array;
}

/** A decoded `ViewEvent`. */
export type ViewMessage =
  | { kind: 'ready'; adapter: string }
  | { kind: 'pick'; pick: PickEvent }
  | { kind: 'camera'; pose: CameraPose }
  | { kind: 'moved'; pose: CameraPose; fov: number; orthographic: boolean }
  | { kind: 'still'; still: StillImage };

const phases: Record<PickPhase, PickEvent['phase']> = {
  [PickPhase.Down]: 'down',
  [PickPhase.Move]: 'move',
  [PickPhase.Up]: 'up',
  [PickPhase.Hover]: 'hover',
};

/** A wire `CameraPose` as a plain object. */
export function decodePose(pose: WireCameraPose): CameraPose {
  return { focus: triple(pose.focus()), yaw: pose.yaw(), pitch: pose.pitch(), radius: pose.radius() };
}

/** Decodes an event from the view; null for kinds the engine does not handle. */
export function decodeViewEvent(bytes: Uint8Array): ViewMessage | null {
  const event = ViewEvent.getRootAsViewEvent(new flatbuffers.ByteBuffer(bytes));
  switch (event.bodyType()) {
    case ViewEventBody.ViewReady: {
      const ready = event.body(new ViewReady()) as ViewReady;
      return { kind: 'ready', adapter: ready.adapter() ?? 'WebGPU' };
    }
    case ViewEventBody.Pick: {
      const pick = event.body(new Pick()) as Pick;
      const hit = pick.hit();
      const uv = hit ? pick.uv() : null;
      return {
        kind: 'pick',
        pick: {
          phase: phases[pick.phase()] ?? 'move',
          uv: uv && { u: uv.x(), v: uv.y() },
          position: hit ? triple(pick.position()) : null,
          triangle: hit ? pick.triangle() : -1,
        },
      };
    }
    case ViewEventBody.CameraMoved: {
      const moved = event.body(new CameraMoved()) as CameraMoved;
      const pose = moved.pose();
      return pose
        ? { kind: 'moved', pose: decodePose(pose), fov: moved.fov(), orthographic: moved.orthographic() }
        : null;
    }
    case ViewEventBody.CameraChanged: {
      const pose = (event.body(new CameraChanged()) as CameraChanged).pose();
      return pose ? { kind: 'camera', pose: decodePose(pose) } : null;
    }
    case ViewEventBody.Still: {
      const still = event.body(new Still()) as Still;
      return {
        kind: 'still',
        // A copy: the event buffer belongs to the view.
        still: { id: still.id(), width: still.width(), height: still.height(), rgba: (still.rgbaArray() ?? new Uint8Array()).slice() },
      };
    }
    default:
      return null;
  }
}
