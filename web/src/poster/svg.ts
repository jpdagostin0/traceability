// Renders a frame as an SVG poster without a GPU: triangles painted back to
// front, shaded flat per triangle like the lit view, and merged into one
// <path> per run of equal colour to keep the file small.
import type { CameraPose, Stroke } from '../engine/types';
import { framingPose, nearPlane, posterCamera, type PosterCamera } from './camera';
import type { PosterFrame, PosterMesh } from './frame';
import { shade, toLinear } from './shading';
import { annotationTextureSize, strokeRuns, UvLocator } from './strokes';

/** What a poster looks like besides the frame. */
export interface PosterOptions {
  width: number;
  height: number;
  /** The camera when the frame's keyframes give none; null frames the scene as the view does. */
  camera: CameraPose | null;
  /** Theme background, `#rrggbb`, unless the frame's `t.view.background` replaces it. */
  background: string;
  /** Ground grid colour, `#rrggbb`. */
  grid: string;
  /** Strokes drawn on the model besides the frame's own (the user's annotations). */
  strokes?: Stroke[];
  /** The scene's title and description, as the SVG's `<title>` and `<desc>` for screen readers. */
  title?: string | null;
  description?: string | null;
}

/** A finished poster. */
export interface Poster {
  svg: string;
  /** The camera it was drawn from. */
  camera: CameraPose;
}

/** Colour channels are rounded to multiples of this (of 255), so neighbouring triangles share colours. */
const colorStep = 3;
/** Pixels each opaque triangle grows by to close anti-aliasing seams. */
const seamOverlap = 0.4;
/** Longest a grown corner may move, in pixels, so slivers do not spike. */
const miterLimit = 1.2;
/**
 * Lit scenes are painted back to front in this many depth slabs, sorted by
 * colour within a slab so runs of one colour share a <path>. Triangles that
 * overlap within one thin slab are rare once back faces are culled.
 */
const depthSlabs = 48;
/** How much nearer drawings count, as a share of the scene's depth range. */
const drawingBias = 0.01;
/** Triangles smaller than this many square pixels are left out. */
const minArea = 0.02;
/** Grid of the view (scene.rs): 20 cells of 0.5 units, cells at 35 % opacity. */
const gridCells = 20;
const gridSpacing = 0.5;
const gridCellAlpha = 0.35;
/** Gizmo line width in pixels (scene.rs `thin_lines`). */
const gridLineWidth = 1.5;

/** Something painted: a filled path piece or a stroked polyline. */
interface Item {
  /** Distance in front of the camera; larger is painted first. */
  depth: number;
  /** Paint order among equal depths and in flat views. */
  order: number;
  /** Drawings (1) paint over the model (0) at the same depth, as their depth bias makes them in the view. */
  layer: number;
  fill: string | null;
  stroke: string | null;
  width: number;
  opacity: number;
  /** Pixel positions x, y, ... of a polygon (closed when filled) or polyline. */
  points: number[];
}

/** A coordinate with one decimal, without a leading zero (`.5`, `-1.2`). */
function num(value: number): string {
  const rounded = Math.round(value * 10) / 10;
  const text = String(rounded === 0 ? 0 : rounded);
  return text.replace(/^(-?)0\./, '$1.');
}

/** Numbers joined the short way SVG paths allow: a minus sign needs no space before it. */
function join(values: number[]): string {
  let out = '';
  values.forEach((value, i) => {
    const text = num(value);
    out += i > 0 && !text.startsWith('-') ? ` ${text}` : text;
  });
  return out;
}

/**
 * Polygons (filled) or polylines as one path's data, all relative: each
 * subpath moves from where the last one left the pen (its start after `z`).
 */
function pathData(shapes: number[][], close: boolean): string {
  let out = '';
  let pen: [number, number] | null = null;
  for (const points of shapes) {
    const r = points.map((v) => Math.round(v * 10) / 10);
    const relative: number[] = [];
    for (let i = 2; i < r.length; i += 2) relative.push(r[i]! - r[i - 2]!, r[i + 1]! - r[i - 1]!);
    const move = pen ? `m${join([r[0]! - pen[0], r[1]! - pen[1]])}` : `M${join([r[0]!, r[1]!])}`;
    out += `${move}l${join(relative)}${close ? 'z' : ''}`;
    pen = close ? [r[0]!, r[1]!] : [r[r.length - 2]!, r[r.length - 1]!];
  }
  return out;
}

/** `#rrggbb` from sRGB components in [0, 1], quantised by `step`. */
function hex(rgb: readonly number[], step = colorStep): string {
  return `#${rgb
    .map((c) => {
      const v = Math.min(255, Math.round(Math.round(Math.min(Math.max(c, 0), 1) * 255) / step) * step);
      return v.toString(16).padStart(2, '0');
    })
    .join('')}`;
}

/**
 * A triangle with its edges pushed `seamOverlap` pixels outwards (corners
 * mitred, capped at `miterLimit`): anti-aliasing leaves hairline gaps
 * between triangles that only touch, and an outline in the fill colour would
 * cost bytes per path.
 */
function grow(xy: number[]): number[] {
  const p = [0, 1, 2].map((i) => [xy[i * 2]!, xy[i * 2 + 1]!] as const);
  const area = (p[1]![0] - p[0]![0]) * (p[2]![1] - p[0]![1]) - (p[2]![0] - p[0]![0]) * (p[1]![1] - p[0]![1]);
  const sign = area > 0 ? 1 : -1;
  // Outward unit normal of the edge from corner i to corner i + 1.
  const normals = [0, 1, 2].map((i) => {
    const [a, b] = [p[i]!, p[(i + 1) % 3]!];
    const [dx, dy] = [b[0] - a[0], b[1] - a[1]];
    const length = Math.hypot(dx, dy) || 1;
    return [(sign * dy) / length, (-sign * dx) / length] as const;
  });
  return p.flatMap((corner, i) => {
    const [n1, n2] = [normals[(i + 2) % 3]!, normals[i]!];
    const bisector = [n1[0] + n2[0], n1[1] + n2[1]];
    const scale = seamOverlap / Math.max(1 + n1[0] * n2[0] + n1[1] * n2[1], 1e-6);
    const length = Math.min(Math.hypot(bisector[0]!, bisector[1]!) * scale, miterLimit);
    const unit = Math.hypot(bisector[0]!, bisector[1]!) || 1;
    return [corner[0] + (bisector[0]! / unit) * length, corner[1] + (bisector[1]! / unit) * length];
  });
}

/** For each model triangle, 1 + the index of its shape, 0 outside every shape. */
function shapeOfTriangles(frame: PosterFrame): Uint32Array {
  const shapes = new Uint32Array(frame.model.indices.length / 3);
  frame.shapes.forEach(({ first, count }, i) => shapes.fill(i + 1, first, Math.min(first + count, shapes.length)));
  return shapes;
}

/** Whether triangle `t` of the model lies in a closed shape. */
function closedTriangles(frame: PosterFrame): Uint8Array {
  const closed = new Uint8Array(frame.model.indices.length / 3);
  for (const { first, count } of frame.shapes.filter((shape) => shape.closed)) closed.fill(1, first, Math.min(first + count, closed.length));
  return closed;
}

/** Projected vertices of a mesh: x, y, depth per vertex; NaN depth where clipped. */
function projectMesh(mesh: PosterMesh, camera: PosterCamera, orthographic: boolean): Float64Array {
  const out = new Float64Array((mesh.positions.length / 3) * 3);
  for (let i = 0; i < mesh.positions.length / 3; i++) {
    const p = camera.project([mesh.positions[i * 3]!, mesh.positions[i * 3 + 1]!, mesh.positions[i * 3 + 2]!]);
    const clipped = !p || (!orthographic && p.depth < nearPlane);
    out.set(clipped ? [0, 0, Number.NaN] : [p.x, p.y, p.depth], i * 3);
  }
  return out;
}

/** The triangles of `mesh` as items, shaded and culled. */
function meshItems(
  mesh: PosterMesh,
  camera: PosterCamera,
  frame: PosterFrame,
  options: { closed: Uint8Array | null; layer: number; orderBase: number },
): Item[] {
  const { style } = frame;
  const screen = projectMesh(mesh, camera, style.orthographic);
  const unlitTriangles = new Uint8Array(mesh.indices.length / 3);
  if (style.flat) unlitTriangles.fill(1);
  else {
    for (let i = 0; i + 1 < mesh.unlit.length; i += 2) unlitTriangles.fill(1, Math.floor(mesh.unlit[i]! / 3), Math.floor(mesh.unlit[i + 1]! / 3));
  }
  const items: Item[] = [];
  const { indices, normals, colors, positions } = mesh;
  for (let t = 0; t < indices.length / 3; t++) {
    const v = [indices[t * 3]!, indices[t * 3 + 1]!, indices[t * 3 + 2]!];
    const depths = v.map((i) => screen[i * 3 + 2]!);
    if (depths.some(Number.isNaN)) continue;
    const xy = v.flatMap((i) => [screen[i * 3]!, screen[i * 3 + 1]!]);
    const area = ((xy[2]! - xy[0]!) * (xy[5]! - xy[1]!) - (xy[4]! - xy[0]!) * (xy[3]! - xy[1]!)) / 2;
    if (Math.abs(area) < minArea) continue;

    const centroid = [0, 1, 2].map((k) => (positions[v[0]! * 3 + k]! + positions[v[1]! * 3 + k]! + positions[v[2]! * 3 + k]!) / 3);
    const normal = [0, 1, 2].map((k) => normals[v[0]! * 3 + k]! + normals[v[1]! * 3 + k]! + normals[v[2]! * 3 + k]!) as [number, number, number];
    const length = Math.hypot(...normal) || 1;
    const n = normal.map((c) => c / length) as [number, number, number];
    const toEye = (
      style.orthographic ? camera.back : centroid.map((c, k) => camera.eye[k]! - c)
    ) as [number, number, number];
    const eyeLength = Math.hypot(...toEye) || 1;
    const view = toEye.map((c) => c / eyeLength) as [number, number, number];
    const facing = n[0] * view[0] + n[1] * view[1] + n[2] * view[2];
    // A closed shape's back faces are always behind its front ones.
    if (options.closed?.[t] && facing < 0 && !style.flat) continue;

    const rgba = [0, 1, 2, 3].map((k) => (colors[v[0]! * 4 + k]! + colors[v[1]! * 4 + k]! + colors[v[2]! * 4 + k]!) / 3);
    const opacity = Math.round(Math.min(Math.max(rgba[3]!, 0), 1) * 100) / 100;
    // Unlit drawings come out in their own sRGB colours (parts.rs pre-inverts the tone mapping).
    const srgb = unlitTriangles[t] ? rgba.slice(0, 3) : shade(rgba.slice(0, 3).map(toLinear) as [number, number, number], n, view);
    items.push({
      depth: (depths[0]! + depths[1]! + depths[2]!) / 3,
      order: options.orderBase + t,
      layer: options.layer,
      fill: hex(srgb),
      stroke: null,
      width: 0,
      opacity,
      points: opacity >= 1 ? grow(xy) : xy,
    });
  }
  return items;
}

/** The view's ground grid (scene.rs `grid`) as lines clipped to the near plane, painted under the scene. */
function gridItems(camera: PosterCamera, color: string, orthographic: boolean): Item[] {
  const reach = (gridCells * gridSpacing) / 2;
  const lines: { from: [number, number, number]; to: [number, number, number]; alpha: number }[] = [];
  for (let i = 0; i <= gridCells; i++) {
    const at = -reach + i * gridSpacing;
    lines.push({ from: [at, 0, -reach], to: [at, 0, reach], alpha: gridCellAlpha }, { from: [-reach, 0, at], to: [reach, 0, at], alpha: gridCellAlpha });
  }
  lines.push({ from: [-reach, 0, 0], to: [reach, 0, 0], alpha: 1 }, { from: [0, 0, -reach], to: [0, 0, reach], alpha: 1 });
  const depthOf = (p: [number, number, number]) => p.reduce((sum, c, k) => sum + (camera.eye[k]! - c) * camera.back[k]!, 0);
  const items: Item[] = [];
  for (const { from, to, alpha } of lines) {
    let [a, b] = [from, to];
    if (!orthographic) {
      const [da, db] = [depthOf(a), depthOf(b)];
      if (da < nearPlane && db < nearPlane) continue;
      const lerp = (s: number) => a.map((c, k) => c + (b[k]! - c) * s) as [number, number, number];
      if (da < nearPlane) a = lerp((nearPlane * 1.01 - da) / (db - da));
      else if (db < nearPlane) b = lerp((nearPlane * 1.01 - da) / (db - da));
    }
    const [pa, pb] = [camera.project(a), camera.project(b)];
    if (!pa || !pb) continue;
    items.push({ depth: Infinity, order: items.length, layer: 0, fill: null, stroke: color, width: gridLineWidth, opacity: alpha, points: [pa.x, pa.y, pb.x, pb.y] });
  }
  return items;
}

/** Strokes on the model's visible side, as polylines over the scene. */
function strokeItems(frame: PosterFrame, strokes: Stroke[], camera: PosterCamera): Item[] {
  if (strokes.length === 0 || frame.model.indices.length === 0) return [];
  const locator = new UvLocator(frame.model);
  const shapeOf = shapeOfTriangles(frame);
  const { normals, indices, uvs, positions } = frame.model;
  const visible = (t: number, at: [number, number, number]) => {
    const n = [0, 1, 2].map((k) => normals[indices[t * 3]! * 3 + k]! + normals[indices[t * 3 + 1]! * 3 + k]! + normals[indices[t * 3 + 2]! * 3 + k]!);
    const toEye = frame.style.orthographic ? camera.back : at.map((c, k) => camera.eye[k]! - c);
    return n[0]! * toEye[0]! + n[1]! * toEye[1]! + n[2]! * toEye[2]! > 0;
  };
  /** Screen pixels per UV unit on triangle `t`, for the stroke width. */
  const scale = (t: number) => {
    const v = [indices[t * 3]!, indices[t * 3 + 1]!, indices[t * 3 + 2]!];
    const s = v.map((i) => camera.project([positions[i * 3]!, positions[i * 3 + 1]!, positions[i * 3 + 2]!]));
    if (s.some((p) => !p)) return 0;
    const screenArea = Math.abs((s[1]!.x - s[0]!.x) * (s[2]!.y - s[0]!.y) - (s[2]!.x - s[0]!.x) * (s[1]!.y - s[0]!.y));
    const uv = v.map((i) => [uvs[i * 2]!, uvs[i * 2 + 1]!]);
    const uvArea = Math.abs((uv[1]![0]! - uv[0]![0]!) * (uv[2]![1]! - uv[0]![1]!) - (uv[2]![0]! - uv[0]![0]!) * (uv[1]![1]! - uv[0]![1]!));
    return uvArea > 0 ? Math.sqrt(screenArea / uvArea) : 0;
  };
  const items: Item[] = [];
  for (const stroke of strokes) {
    for (const run of strokeRuns(locator, stroke, (t) => shapeOf[t]!)) {
      let points: number[] = [];
      let width = 0;
      const flush = () => {
        if (points.length >= 4) {
          items.push({ depth: -Infinity, order: items.length, layer: 2, fill: null, stroke: hex(colorComponents(stroke.color), 1), width, opacity: 1, points });
        }
        points = [];
      };
      for (const point of run) {
        const p = camera.project(point.position);
        if (!p || !visible(point.triangle, point.position)) {
          flush();
          continue;
        }
        if (points.length === 0) width = Math.max(0.5, (stroke.width / annotationTextureSize) * scale(point.triangle));
        points.push(p.x, p.y);
      }
      // A single dot still shows as a round cap.
      if (points.length === 2) points.push(points[0]! + 0.01, points[1]!);
      flush();
    }
  }
  return items;
}

/** `#rgb` or `#rrggbb` as sRGB components; anything else is the default stroke red. */
function colorComponents(color: string): number[] {
  const short = /^#([0-9a-f])([0-9a-f])([0-9a-f])$/i.exec(color);
  const long = /^#([0-9a-f]{2})([0-9a-f]{2})([0-9a-f]{2})/i.exec(color);
  const parts = short ? short.slice(1).map((c) => c + c) : long ? long.slice(1) : ['f9', '26', '72'];
  return parts.map((c) => Number.parseInt(c, 16) / 255);
}

/** Paints items in order, one `<path>` per run of items that look the same. */
function emit(items: Item[]): string {
  let out = '';
  let i = 0;
  while (i < items.length) {
    const first = items[i]!;
    const shapes = [first.points];
    let j = i + 1;
    while (j < items.length && items[j]!.fill === first.fill && items[j]!.stroke === first.stroke && items[j]!.width === first.width && items[j]!.opacity === first.opacity) {
      shapes.push(items[j]!.points);
      j++;
    }
    const d = pathData(shapes, first.fill !== null);
    const opacity = first.opacity < 1 ? ` opacity="${first.opacity}"` : '';
    if (first.fill) {
      out += `<path fill="${first.fill}"${opacity} d="${d}"/>`;
    } else {
      out += `<path fill="none" stroke="${first.stroke}" stroke-width="${num(first.width)}" stroke-linecap="round" stroke-linejoin="round"${opacity} d="${d}"/>`;
    }
    i = j;
  }
  return out;
}

const escapeXml = (text: string) => text.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');

/** The poster's `<title>` and `<desc>`, its text alternative wherever the SVG goes. */
function accessibleText({ title, description }: PosterOptions): string {
  const name = title?.trim() || 'Scene preview';
  const desc = description?.trim();
  return `<title>${escapeXml(name)}</title>${desc ? `<desc>${escapeXml(desc)}</desc>` : ''}`;
}

/**
 * Draws `frame` as an SVG of `options.width` x `options.height`, from the
 * frame's keyframed camera, else `options.camera`, else the framing the view
 * picks, with the view's field of view and projection.
 */
export function renderPosterSvg(frame: PosterFrame, options: PosterOptions): Poster {
  const { width, height } = options;
  const { style } = frame;
  const pose = frame.camera ?? options.camera ?? framingPose(frame.model, frame.drawing, style, width / Math.max(height, 1));
  const camera = posterCamera(pose, style, width, height);
  const model = meshItems(frame.model, camera, frame, { closed: closedTriangles(frame), layer: 0, orderBase: 0 });
  const drawing = meshItems(frame.drawing, camera, frame, { closed: null, layer: 1, orderBase: frame.model.indices.length / 3 });
  let scene = [...model, ...drawing];
  // Flat views paint in index order (2D); lit ones are depth tested, approximated back to front.
  if (!style.flat && scene.length > 0) {
    const depths = scene.map((item) => item.depth);
    const [near, far] = [Math.min(...depths), Math.max(...depths)];
    const range = Math.max(far - near, 1e-9);
    // Drawings count as a little nearer, standing in for the view's depth bias.
    const depth = (item: Item) => item.depth - item.layer * range * drawingBias;
    const slab = (item: Item) => Math.min(depthSlabs - 1, Math.max(0, Math.floor(((far - depth(item)) / range) * depthSlabs)));
    const key = (item: Item) => `${item.fill}${item.opacity}`;
    scene.sort(
      (a, b) =>
        slab(a) - slab(b) || a.layer - b.layer || (key(a) < key(b) ? -1 : key(a) > key(b) ? 1 : 0) || depth(b) - depth(a) || a.order - b.order,
    );
  }
  scene = [...(style.grid ? gridItems(camera, options.grid, style.orthographic) : []), ...scene];
  scene.push(...strokeItems(frame, [...frame.strokes, ...(options.strokes ?? [])], camera));

  const background = style.background ? hex(style.background.slice(0, 3), 1) : options.background;
  const svg =
    `<svg xmlns="http://www.w3.org/2000/svg" width="${width}" height="${height}" viewBox="0 0 ${width} ${height}" role="img">` +
    accessibleText(options) +
    `<rect width="${width}" height="${height}" fill="${background}"/>${emit(scene)}</svg>`;
  return { svg, camera: pose };
}
