// Strokes drawn on the model (`pl:stroke`, user strokes) for posters: the
// view paints them into the annotation texture, so each UV point is mapped
// back onto the surface through the triangle whose UVs hold it.
import type { Stroke } from '../engine/types';
import type { PosterMesh } from './frame';

/** Side of the annotation texture in pixels (viewport/annotations/layer.ts): stroke widths are in its pixels. */
export const annotationTextureSize = 1024;

/** Cells per side of the UV grid that narrows down the triangles to test. */
const cells = 64;

/** A stroke point on the surface. */
export interface SurfacePoint {
  position: [number, number, number];
  /** The model triangle it lies on. */
  triangle: number;
}

/** Finds the surface point of a UV position; built once per frame. */
export class UvLocator {
  private readonly grid: number[][] = Array.from({ length: cells * cells }, () => []);

  constructor(private readonly mesh: PosterMesh) {
    const { uvs, indices } = mesh;
    for (let t = 0; t < indices.length / 3; t++) {
      const us = [0, 1, 2].map((k) => uvs[indices[t * 3 + k]! * 2]!);
      const vs = [0, 1, 2].map((k) => uvs[indices[t * 3 + k]! * 2 + 1]!);
      const [u0, u1] = [this.cell(Math.min(...us)), this.cell(Math.max(...us))];
      const [v0, v1] = [this.cell(Math.min(...vs)), this.cell(Math.max(...vs))];
      for (let v = v0; v <= v1; v++) for (let u = u0; u <= u1; u++) this.grid[v * cells + u]!.push(t);
    }
  }

  private cell(x: number): number {
    return Math.min(cells - 1, Math.max(0, Math.floor(x * cells)));
  }

  /** Every surface point at (`u`, `v`): shapes share the annotation texture, so a UV lies on each of them. */
  locate(u: number, v: number): SurfacePoint[] {
    const { uvs, indices, positions } = this.mesh;
    const hits: SurfacePoint[] = [];
    for (const t of this.grid[this.cell(v) * cells + this.cell(u)]!) {
      const [a, b, c] = [indices[t * 3]!, indices[t * 3 + 1]!, indices[t * 3 + 2]!];
      const [ax, ay, bx, by, cx, cy] = [uvs[a * 2]!, uvs[a * 2 + 1]!, uvs[b * 2]!, uvs[b * 2 + 1]!, uvs[c * 2]!, uvs[c * 2 + 1]!];
      const det = (bx - ax) * (cy - ay) - (cx - ax) * (by - ay);
      if (Math.abs(det) < 1e-12) continue;
      const wb = ((u - ax) * (cy - ay) - (cx - ax) * (v - ay)) / det;
      const wc = ((bx - ax) * (v - ay) - (u - ax) * (by - ay)) / det;
      const wa = 1 - wb - wc;
      const eps = -1e-6;
      if (wa < eps || wb < eps || wc < eps) continue;
      const position = [0, 1, 2].map((k) => wa * positions[a * 3 + k]! + wb * positions[b * 3 + k]! + wc * positions[c * 3 + k]!);
      hits.push({ position: position as [number, number, number], triangle: t });
    }
    return hits;
  }
}

/**
 * The pen-down runs of a stroke as surface points, one run per surface
 * (`surfaceOf` a triangle) it crosses; a NaN pair, or leaving a surface,
 * lifts the pen there.
 */
export function strokeRuns(locator: UvLocator, stroke: Stroke, surfaceOf: (triangle: number) => number): SurfacePoint[][] {
  const runs: SurfacePoint[][] = [];
  let open = new Map<number, SurfacePoint[]>();
  for (let i = 0; i + 1 < stroke.points.length; i += 2) {
    const [u, v] = [stroke.points[i]!, stroke.points[i + 1]!];
    const hits = Number.isNaN(u) || Number.isNaN(v) ? [] : locator.locate(u, v);
    const next = new Map<number, SurfacePoint[]>();
    for (const hit of hits) {
      const surface = surfaceOf(hit.triangle);
      // Seams: the first triangle found on a surface carries the point.
      if (next.has(surface)) continue;
      const run = open.get(surface) ?? [];
      run.push(hit);
      next.set(surface, run);
    }
    for (const [surface, run] of open) if (!next.has(surface)) runs.push(run);
    open = next;
  }
  runs.push(...open.values());
  return runs;
}
