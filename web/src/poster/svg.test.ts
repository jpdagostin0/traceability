import * as flatbuffers from 'flatbuffers';
import { describe, expect, it } from 'vitest';
import { ColorT, FrameT, MeshT, ScriptResponseBody, ScriptResponseT, ShapeT, Vec2T, Vec3T } from '../proto/pipeline';
import { decodePosterFrame, type PosterFrame, type PosterMesh, type PosterStyle } from './frame';
import { renderPosterSvg, type PosterOptions } from './svg';

const lit: PosterStyle = { orthographic: false, orbit: true, grid: false, background: null, flat: false, frameAspect: null };
const options: PosterOptions = { width: 640, height: 360, camera: null, background: '#272822', grid: '#75715e' };

/** A unit cube of 12 triangles, four vertices per face with the face normal and UVs, in `color`. */
function cube(color: [number, number, number, number] = [0.65, 0.89, 0.18, 1]): PosterMesh {
  const positions: number[] = [];
  const normals: number[] = [];
  const uvs: number[] = [];
  const indices: number[] = [];
  for (let axis = 0; axis < 3; axis++) {
    for (const side of [-1, 1]) {
      const [u, v] = [(axis + 1) % 3, (axis + 2) % 3];
      const base = positions.length / 3;
      for (const [a, b] of [[-1, -1], [1, -1], [1, 1], [-1, 1]] as const) {
        const p = [0, 0, 0];
        p[axis] = side;
        p[u] = a;
        p[v] = b;
        positions.push(...p);
        const n = [0, 0, 0];
        n[axis] = side;
        normals.push(...n);
        uvs.push((a + 1) / 2, (b + 1) / 2);
      }
      indices.push(base, base + 1, base + 2, base, base + 2, base + 3);
    }
  }
  const count = positions.length / 3;
  return {
    positions: new Float32Array(positions),
    normals: new Float32Array(normals),
    uvs: new Float32Array(uvs),
    colors: new Float32Array(Array.from({ length: count }, () => color).flat()),
    indices: new Uint32Array(indices),
    unlit: new Uint32Array(),
  };
}

const empty = (): PosterMesh => ({ ...cube(), positions: new Float32Array(), normals: new Float32Array(), uvs: new Float32Array(), colors: new Float32Array(), indices: new Uint32Array() });

const frame = (patch: Partial<PosterFrame> = {}): PosterFrame => ({
  time: 0,
  model: cube(),
  drawing: empty(),
  camera: null,
  style: lit,
  strokes: [],
  shapes: [{ first: 0, count: 12, closed: true }],
  ...patch,
});

/** Subpaths (`M`/`m` moves) in the SVG's `<path>`s with a fill colour. */
const filledShapes = (svg: string) => [...svg.matchAll(/<path fill="#[0-9a-f]{6}"[^>]* d="([^"]*)"/g)].reduce((n, m) => n + (m[1]!.match(/[Mm]/g)?.length ?? 0), 0);

describe('renderPosterSvg', () => {
  it('draws the front faces of a closed shape on the background', () => {
    const { svg } = renderPosterSvg(frame(), options);
    expect(svg).toMatch(/^<svg xmlns="http:\/\/www\.w3\.org\/2000\/svg" width="640" height="360" viewBox="0 0 640 360" role="img">/);
    expect(svg).toContain('<rect width="640" height="360" fill="#272822"/>');
    expect(svg.endsWith('</svg>')).toBe(true);
    // From the three-quarter view three faces of the cube show: six triangles of twelve.
    expect(filledShapes(svg)).toBe(6);
    // An open shape keeps its back faces (the view is double sided).
    expect(filledShapes(renderPosterSvg(frame({ shapes: [] }), options).svg)).toBe(12);
  });

  it('carries the scene title and description as <title> and <desc>', () => {
    const { svg } = renderPosterSvg(frame(), { ...options, title: 'Cube & co', description: 'A green cube, a < b.' });
    expect(svg).toContain('role="img"><title>Cube &amp; co</title><desc>A green cube, a &lt; b.</desc><rect');
    const untitled = renderPosterSvg(frame(), options).svg;
    expect(untitled).toContain('<title>Scene preview</title><rect');
    expect(untitled).not.toContain('<desc>');
  });

  it('shades lit faces differently and keeps unlit drawings in their own colour', () => {
    // Orthographic: one view direction, so one colour per face.
    const { svg } = renderPosterSvg(frame({ style: { ...lit, orthographic: true } }), options);
    const fills = new Set([...svg.matchAll(/fill="(#[0-9a-f]{6})"/g)].map((m) => m[1]));
    // Background plus three differently lit faces.
    expect(fills.size).toBe(4);
    const drawing = { ...cube([1, 0, 0, 1]), unlit: new Uint32Array([0, 36]) };
    const unlit = renderPosterSvg(frame({ model: empty(), shapes: [], drawing }), options).svg;
    expect(unlit).toContain('fill="#ff0000"');
  });

  it('paints flat views in index order without culling, translucent ones with opacity', () => {
    const half = cube([0, 0, 1, 0.5]);
    const { svg } = renderPosterSvg(frame({ model: half, style: { ...lit, flat: true } }), options);
    expect(filledShapes(svg)).toBe(12);
    expect(svg).toContain('opacity="0.5"');
    expect(svg).toContain('fill="#0000ff"');
  });

  it('draws the grid, the frame background and strokes on visible faces', () => {
    const style = { ...lit, grid: true, background: [1, 1, 1, 1] as [number, number, number, number] };
    // A stroke across the middle of every face; only the visible ones are drawn.
    const strokes = [{ color: '#123456', width: 64, points: [0.2, 0.5, 0.8, 0.5] }];
    const faces = Array.from({ length: 6 }, (_, i) => ({ first: i * 2, count: 2, closed: false }));
    const { svg } = renderPosterSvg(frame({ style, strokes, shapes: faces }), options);
    expect(svg).toContain('fill="#ffffff"');
    expect(svg).toContain('stroke="#75715e"');
    const stroke = /<path fill="none" stroke="#123456" stroke-width="([\d.]+)"[^>]* d="([^"]*)"/.exec(svg);
    expect(stroke).not.toBeNull();
    expect(Number(stroke![1])).toBeGreaterThan(4);
    // Each face is a surface of its own holding the stroke; the three facing away drop it.
    const runs = [...svg.matchAll(/stroke="#123456"[^>]* d="([^"]*)"/g)].reduce((n, m) => n + m[1]!.match(/[Mm]/g)!.length, 0);
    expect(runs).toBe(3);
  });

  it('uses the keyframed camera over the given one over framing', () => {
    const given = { focus: [0, 0, 0] as [number, number, number], yaw: 0, pitch: 0, radius: 10 };
    const keyed = { ...given, radius: 20 };
    expect(renderPosterSvg(frame(), options).camera.yaw).toBe(0.6);
    expect(renderPosterSvg(frame(), { ...options, camera: given }).camera).toEqual(given);
    expect(renderPosterSvg(frame({ camera: keyed }), { ...options, camera: given }).camera).toEqual(keyed);
  });

  it('keeps a dense scene small', () => {
    // A 64 x 64 sphere grid: 8192 triangles.
    const positions: number[] = [];
    const indices: number[] = [];
    const n = 64;
    for (let i = 0; i <= n; i++) {
      for (let j = 0; j <= n; j++) {
        const [theta, phi] = [(i / n) * Math.PI, (j / n) * 2 * Math.PI];
        positions.push(Math.sin(theta) * Math.cos(phi), Math.cos(theta), Math.sin(theta) * Math.sin(phi));
      }
    }
    for (let i = 0; i < n; i++) {
      for (let j = 0; j < n; j++) {
        const a = i * (n + 1) + j;
        indices.push(a, a + n + 1, a + 1, a + 1, a + n + 1, a + n + 2);
      }
    }
    const count = positions.length / 3;
    const sphere: PosterMesh = {
      positions: new Float32Array(positions),
      normals: new Float32Array(positions),
      uvs: new Float32Array(count * 2),
      colors: new Float32Array(Array.from({ length: count }, () => [0.4, 0.85, 0.94, 1]).flat()),
      indices: new Uint32Array(indices),
      unlit: new Uint32Array(),
    };
    const { svg } = renderPosterSvg(frame({ model: sphere, shapes: [{ first: 0, count: indices.length / 3, closed: true }] }), options);
    expect(svg.length).toBeLessThan(150_000);
  });
});

describe('decodePosterFrame', () => {
  it('reads the meshes, closed shapes and strokes of a Frame response', () => {
    const v3 = (x: number, y: number, z: number) => new Vec3T(x, y, z);
    const mesh = new MeshT(
      [v3(0, 0, 0), v3(1, 0, 0), v3(0, 1, 0)],
      [v3(0, 0, 1), v3(0, 0, 1), v3(0, 0, 1)],
      [new Vec2T(0, 0), new Vec2T(1, 0), new Vec2T(0, 1)],
      [new ColorT(1, 0, 0, 1)],
      [0, 1, 2],
      [0, 3],
    );
    const shape = new ShapeT('sphere', 'ball', 0, 1, [], null, null, 4);
    const body = new FrameT(1.5, mesh, [], [], [], [shape], 0, 0, [], null, null, null);
    const builder = new flatbuffers.Builder(256);
    builder.finish(new ScriptResponseT(7, [], ScriptResponseBody.Frame, body).pack(builder));
    const decoded = decodePosterFrame(builder.asUint8Array());
    expect(decoded.time).toBe(1.5);
    expect(Array.from(decoded.model.positions)).toEqual([0, 0, 0, 1, 0, 0, 0, 1, 0]);
    // Missing colours become white, as in the view.
    expect(Array.from(decoded.model.colors)).toEqual([1, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1]);
    expect(Array.from(decoded.model.unlit)).toEqual([0, 3]);
    expect(decoded.shapes).toEqual([{ first: 0, count: 1, closed: true }]);
    expect(decoded.drawing.indices.length).toBe(0);
    expect(decoded.camera).toBeNull();
    expect(decoded.style).toMatchObject({ orthographic: false, grid: true, flat: false, frameAspect: null });
  });
});
