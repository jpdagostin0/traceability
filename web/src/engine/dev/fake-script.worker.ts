// Development stand-in for the script stage: answers every request with a
// breathing torus built in TypeScript, so the view and the engine can be
// exercised without the Lua runtime. `error(` in a script yields a
// ScriptError, `while true` hangs the worker (to exercise the watchdog).
// The ring radius is a scene parameter `R`, as in lua/examples/default.lua.
import * as flatbuffers from 'flatbuffers';
import {
  Color,
  Evaluate,
  ExportObj,
  Frame,
  Label,
  LoadScript,
  Mesh,
  ObjFile,
  Param,
  ParamKind,
  ParamValue,
  SampleTimeline,
  ScriptError,
  ScriptInfo,
  ScriptRequest,
  ScriptRequestBody,
  ScriptResponse,
  ScriptResponseBody,
  TimelineSamples,
  Track,
  Keyframe,
  Easing,
  TrackValue,
  Vec2,
  Vec3,
} from '../../proto/pipeline';

const scope = self as unknown as DedicatedWorkerGlobalScope;
const duration = 8;
const defaultRing = 1.2;
let ring = defaultRing;
const segments = [64, 32] as const;
let source = '';

const smooth = (t: number) => t * t * (3 - 2 * t);
function volumeAt(time: number) {
  const t = ((time % duration) + duration) % duration;
  return t < 4 ? 1.5 + 2.5 * smooth(t / 4) : 4 - 2.5 * smooth((t - 4) / 4);
}
const tubeFor = (volume: number) => Math.sqrt(volume / (2 * Math.PI ** 2 * ring));

function torus(tube: number) {
  const [nu, nv] = segments;
  const positions: number[] = [];
  const normals: number[] = [];
  const uvs: number[] = [];
  for (let j = 0; j <= nv; j++) {
    for (let i = 0; i <= nu; i++) {
      const u = i / nu;
      const v = j / nv;
      const theta = u * Math.PI * 2;
      const phi = v * Math.PI * 2;
      // Seen from outside, u runs to the right and v downwards, like the texture.
      const n = [Math.cos(phi) * Math.cos(theta), -Math.sin(phi), -Math.cos(phi) * Math.sin(theta)];
      const r = ring + tube * Math.cos(phi);
      positions.push(r * Math.cos(theta), -tube * Math.sin(phi), -r * Math.sin(theta));
      normals.push(n[0]!, n[1]!, n[2]!);
      uvs.push(u, v);
    }
  }
  const indices: number[] = [];
  for (let j = 0; j < nv; j++) {
    for (let i = 0; i < nu; i++) {
      const a = j * (nu + 1) + i;
      const b = a + nu + 1;
      indices.push(a, a + 1, b, a + 1, b + 1, b);
    }
  }
  return { positions, normals, uvs, indices: Uint32Array.from(indices) };
}

function vectorOfStructs(builder: flatbuffers.Builder, values: number[], width: number, write: (at: number) => void) {
  const count = values.length / width;
  builder.startVector(width * 4, count, 4);
  for (let i = count - 1; i >= 0; i--) write(i * width);
  return builder.endVector();
}

function respond(id: number, bodyType: ScriptResponseBody, build: (builder: flatbuffers.Builder) => number) {
  const builder = new flatbuffers.Builder(1024);
  const body = build(builder);
  const logs = ScriptResponse.createLogsVector(builder, []);
  builder.finish(ScriptResponse.createScriptResponse(builder, id, logs, bodyType, body));
  return builder.asUint8Array();
}

function frame(builder: flatbuffers.Builder, time: number) {
  const volume = volumeAt(time);
  const tube = tubeFor(volume);
  const mesh = torus(tube);
  const p = vectorOfStructs(builder, mesh.positions, 3, (k) =>
    Vec3.createVec3(builder, mesh.positions[k]!, mesh.positions[k + 1]!, mesh.positions[k + 2]!),
  );
  const n = vectorOfStructs(builder, mesh.normals, 3, (k) =>
    Vec3.createVec3(builder, mesh.normals[k]!, mesh.normals[k + 1]!, mesh.normals[k + 2]!),
  );
  const uv = vectorOfStructs(builder, mesh.uvs, 2, (k) => Vec2.createVec2(builder, mesh.uvs[k]!, mesh.uvs[k + 1]!));
  const c = vectorOfStructs(builder, mesh.uvs, 2, () => Color.createColor(builder, 0xa6 / 255, 0xe2 / 255, 0x2e / 255, 1));
  const indices = Mesh.createIndicesVector(builder, mesh.indices);
  const meshOffset = Mesh.createMesh(builder, p, n, uv, c, indices, 0);
  const labels = [
    Label.createLabel(builder, 0.72, 0.72, builder.createString('$V = 2\\pi^2 R r^2$'), 0),
    Label.createLabel(builder, 0.9, 0.94, builder.createString('outer ring'), 0),
  ];
  const labelVector = Frame.createLabelsVector(builder, labels);
  const values = Frame.createValuesVector(builder, [
    TrackValue.createTrackValue(builder, builder.createString('volume'), volume),
  ]);
  Frame.startFrame(builder);
  Frame.addTime(builder, time);
  Frame.addMesh(builder, meshOffset);
  Frame.addLabels(builder, labelVector);
  Frame.addVolume(builder, volume);
  Frame.addArea(builder, 4 * Math.PI ** 2 * ring * tube);
  Frame.addValues(builder, values);
  return Frame.endFrame(builder);
}

/** Takes the ring radius from a request's `params`, the default when it has none. */
function readRing(params: (index: number) => ParamValue | null, length: number) {
  ring = defaultRing;
  for (let i = 0; i < length; i++) {
    const value = params(i)!;
    if (value.name() === 'R' && value.kind() === ParamKind.Number) ring = Math.min(Math.max(value.number(), 0.6), 2);
  }
}

function handle(bytes: Uint8Array): Uint8Array {
  const request = ScriptRequest.getRootAsScriptRequest(new flatbuffers.ByteBuffer(bytes));
  const id = request.id();
  const fail = (message: string, line = -1) =>
    respond(id, ScriptResponseBody.ScriptError, (b) => ScriptError.createScriptError(b, b.createString(message), line));

  if (request.bodyType() === ScriptRequestBody.LoadScript) {
    source = (request.body(new LoadScript()) as LoadScript).source();
  }
  if (source.includes('while true')) for (;;);
  if (source.includes('error(')) return fail('[string "script"]:1: fake error', 1);

  switch (request.bodyType()) {
    case ScriptRequestBody.LoadScript:
      return respond(id, ScriptResponseBody.ScriptInfo, (b) => {
        const keyframes = Track.createKeyframesVector(b, [
          Keyframe.createKeyframe(b, 0, 1.5, Easing.Linear),
          Keyframe.createKeyframe(b, 4, 4, Easing.Smooth),
          Keyframe.createKeyframe(b, 8, 1.5, Easing.Smooth),
        ]);
        const track = Track.createTrack(b, b.createString('volume'), b.createString('u³'), keyframes);
        const tracks = ScriptInfo.createTracksVector(b, [track]);
        const name = b.createString('R');
        const fallback = ParamValue.createParamValue(b, b.createString('R'), ParamKind.Number, defaultRing, false, 0);
        const label = b.createString('Ring radius R');
        Param.startParam(b);
        Param.addName(b, name);
        Param.addLabel(b, label);
        Param.addKind(b, ParamKind.Number);
        Param.addMin(b, 0.6);
        Param.addMax(b, 2);
        Param.addStep(b, 0.05);
        Param.addDefault(b, fallback);
        const param = Param.endParam(b);
        const params = ScriptInfo.createParamsVector(b, [param]);
        const description = b.createString('A torus whose tube swells and shrinks over the timeline.');
        return ScriptInfo.createScriptInfo(b, b.createString('Breathing torus'), duration, 30, true, tracks, 0, params, description, 0);
      });
    case ScriptRequestBody.Evaluate: {
      const evaluate = request.body(new Evaluate()) as Evaluate;
      readRing((i) => evaluate.params(i), evaluate.paramsLength());
      return respond(id, ScriptResponseBody.Frame, (b) => frame(b, evaluate.time()));
    }
    case ScriptRequestBody.SampleTimeline: {
      const sample = request.body(new SampleTimeline()) as SampleTimeline;
      readRing((i) => sample.params(i), sample.paramsLength());
      const count = sample.samples();
      const times = Array.from({ length: count }, (_, i) => (i / (count - 1)) * duration);
      const volumes = times.map(volumeAt);
      const areas = volumes.map((v) => 4 * Math.PI ** 2 * ring * tubeFor(v));
      return respond(id, ScriptResponseBody.TimelineSamples, (b) =>
        TimelineSamples.createTimelineSamples(
          b,
          TimelineSamples.createTimesVector(b, times),
          TimelineSamples.createVolumesVector(b, volumes),
          TimelineSamples.createAreasVector(b, areas),
        ),
      );
    }
    case ScriptRequestBody.ExportObj: {
      const exportObj = request.body(new ExportObj()) as ExportObj;
      readRing((i) => exportObj.params(i), exportObj.paramsLength());
      const time = exportObj.time();
      const mesh = torus(tubeFor(volumeAt(time)));
      const lines = ['o torus'];
      for (let k = 0; k < mesh.positions.length; k += 3) lines.push(`v ${mesh.positions.slice(k, k + 3).join(' ')}`);
      for (let k = 0; k < mesh.indices.length; k += 3) {
        lines.push(`f ${mesh.indices[k]! + 1} ${mesh.indices[k + 1]! + 1} ${mesh.indices[k + 2]! + 1}`);
      }
      return respond(id, ScriptResponseBody.ObjFile, (b) =>
        ObjFile.createObjFile(b, b.createString('torus.obj'), b.createString(`${lines.join('\n')}\n`)),
      );
    }
    default:
      return fail('unknown request');
  }
}

scope.onmessage = (event: MessageEvent<Uint8Array>) => {
  const response = handle(event.data);
  scope.postMessage(response, [response.buffer]);
};
scope.postMessage('ready');
