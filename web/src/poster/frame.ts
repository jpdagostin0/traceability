// The parts of a `Frame` a poster draws, decoded from the script stage's
// response bytes as the view reads them (crates/view/src/model.rs).
import { Color, Frame, Mesh, Projection, ScriptResponseBody, Shading, Vec2, Vec3 } from '../proto/pipeline';
import { decodePose, readResponse, responseError } from '../engine/messages';
import type { CameraPose, Stroke } from '../engine/types';

/** One of a frame's meshes; colours are sRGB with alpha, four per vertex. */
export interface PosterMesh {
  positions: Float32Array;
  normals: Float32Array;
  uvs: Float32Array;
  colors: Float32Array;
  indices: Uint32Array;
  /** Ranges `[start, end)` of `indices` drawn unlit, as flat pairs. */
  unlit: Uint32Array;
}

/** `t.view` of the frame, as crates/view/src/style.rs reads it. */
export interface PosterStyle {
  orthographic: boolean;
  orbit: boolean;
  grid: boolean;
  /** sRGB with alpha; null keeps the theme background. */
  background: [number, number, number, number] | null;
  flat: boolean;
  /** Width / height of a frame kept whole on narrower canvases; null frames the height only. */
  frameAspect: number | null;
}

/** A shape's triangles in the model mesh. */
export interface PosterShape {
  first: number;
  count: number;
  closed: boolean;
}

/** What a poster draws of one frame. */
export interface PosterFrame {
  time: number;
  model: PosterMesh;
  drawing: PosterMesh;
  /** Where `t.camera` puts the camera at `time`; null without keyframes. */
  camera: CameraPose | null;
  style: PosterStyle;
  /** `pl:stroke` lines, in the annotation texture's UV space. */
  strokes: Stroke[];
  /** The model's shapes as triangle ranges; closed ones (with a volume) never show their back faces. */
  shapes: PosterShape[];
}

const emptyMesh = (): PosterMesh => ({
  positions: new Float32Array(),
  normals: new Float32Array(),
  uvs: new Float32Array(),
  colors: new Float32Array(),
  indices: new Uint32Array(),
  unlit: new Uint32Array(),
});

/** Copies a mesh out of the buffer, filling missing normals, UVs and colours like the view does. */
function readMesh(mesh: Mesh | null): PosterMesh {
  if (!mesh) return emptyMesh();
  const count = mesh.positionsLength();
  const positions = new Float32Array(count * 3);
  const normals = new Float32Array(count * 3);
  const uvs = new Float32Array(count * 2);
  const colors = new Float32Array(count * 4).fill(1);
  const v3 = new Vec3();
  const v2 = new Vec2();
  const c = new Color();
  const normalCount = Math.min(mesh.normalsLength(), count);
  const uvCount = Math.min(mesh.uvsLength(), count);
  const colorCount = Math.min(mesh.colorsLength(), count);
  for (let i = 0; i < count; i++) {
    const p = mesh.positions(i, v3)!;
    positions.set([p.x(), p.y(), p.z()], i * 3);
    if (i < normalCount) {
      const n = mesh.normals(i, v3)!;
      normals.set([n.x(), n.y(), n.z()], i * 3);
    } else normals[i * 3 + 1] = 1;
    if (i < uvCount) {
      const uv = mesh.uvs(i, v2)!;
      uvs.set([uv.x(), uv.y()], i * 2);
    }
    if (i < colorCount) {
      const color = mesh.colors(i, c)!;
      colors.set([color.r(), color.g(), color.b(), color.a()], i * 4);
    }
  }
  const indices = new Uint32Array(mesh.indicesArray() ?? []);
  if (indices.length % 3 !== 0 || indices.some((i) => i >= count)) throw new Error('A frame whose indices do not match its vertices.');
  return { positions, normals, uvs, colors, indices, unlit: new Uint32Array(mesh.unlitArray() ?? []) };
}

function readStyle(frame: Frame): PosterStyle {
  const view = frame.view();
  if (!view) return { orthographic: false, orbit: true, grid: true, background: null, flat: false, frameAspect: null };
  const background = view.background();
  return {
    orthographic: view.projection() === Projection.Orthographic,
    orbit: view.orbit(),
    grid: view.grid(),
    background: background ? [background.r(), background.g(), background.b(), background.a()] : null,
    flat: view.shading() === Shading.Flat,
    frameAspect: view.frameAspect() > 0 ? view.frameAspect() : null,
  };
}

/** Decodes a `ScriptResponse` holding a `Frame`; throws on a script error or another body. */
export function decodePosterFrame(bytes: Uint8Array): PosterFrame {
  const response = readResponse(bytes);
  const problem = responseError(response);
  if (problem) throw new Error(problem.message);
  if (response.bodyType() !== ScriptResponseBody.Frame) throw new Error('The script stage answered without a frame.');
  const frame = response.body(new Frame()) as Frame;
  const strokes = Array.from({ length: frame.strokesLength() }, (_, i) => {
    const stroke = frame.strokes(i)!;
    return { color: stroke.color() ?? '#f92672', width: stroke.width(), points: Array.from(stroke.pointsArray() ?? []) };
  });
  const shapes = Array.from({ length: frame.shapesLength() }, (_, i): PosterShape => {
    const shape = frame.shapes(i)!;
    return { first: shape.firstTriangle(), count: shape.triangleCount(), closed: shape.volume() > 0 };
  });
  return {
    time: frame.time(),
    model: readMesh(frame.mesh()),
    drawing: readMesh(frame.drawing()),
    camera: frame.camera() ? decodePose(frame.camera()!) : null,
    style: readStyle(frame),
    strokes,
    shapes,
  };
}
