// Freehand strokes in UV space, drawn onto the annotation canvas.
import type { Stroke } from '../../engine/types';

/** A UV coordinate, `v` running top to bottom. */
export interface UV {
  u: number;
  v: number;
}

/** Moves longer than this (in UV units, after wrapping) are pointer jumps, not drawing. */
const maxStep = 0.25;

/** The shortest offset from `a` to `b` on a surface that may close on itself. */
function wrappedDelta(a: UV, b: UV): UV {
  const du = b.u - a.u;
  const dv = b.v - a.v;
  return { u: du - Math.round(du), v: dv - Math.round(dv) };
}

/**
 * Draws the segment from `a` to `b`. A segment crossing the seam is drawn as
 * two pieces leaving opposite edges, never as a line across the texture.
 * Returns false when the points are too far apart to connect.
 */
export function drawSegment(ctx: CanvasRenderingContext2D, size: number, a: UV, b: UV): boolean {
  const d = wrappedDelta(a, b);
  if (Math.hypot(d.u, d.v) > maxStep) return false;
  const line = (from: UV, to: UV) => {
    ctx.moveTo(from.u * size, from.v * size);
    ctx.lineTo(to.u * size, to.v * size);
  };
  ctx.beginPath();
  line(a, { u: a.u + d.u, v: a.v + d.v });
  if (Math.abs(a.u + d.u - b.u) > 1e-6 || Math.abs(a.v + d.v - b.v) > 1e-6) {
    line({ u: b.u - d.u, v: b.v - d.v }, b);
  }
  ctx.stroke();
  return true;
}

/** Draws a round dot the width of the current pen. */
export function drawDot(ctx: CanvasRenderingContext2D, size: number, at: UV) {
  ctx.beginPath();
  ctx.arc(at.u * size, at.v * size, ctx.lineWidth / 2, 0, Math.PI * 2);
  ctx.fill();
}

/** Sets the context's colour and width to the stroke's, with round ends. */
export function setPen(ctx: CanvasRenderingContext2D, stroke: Pick<Stroke, 'color' | 'width'>) {
  ctx.strokeStyle = stroke.color;
  ctx.fillStyle = stroke.color;
  ctx.lineWidth = stroke.width;
  ctx.lineCap = 'round';
  ctx.lineJoin = 'round';
}

/** Draws a whole stroke, lifting the pen at NaN pairs and jumps. */
export function drawStroke(ctx: CanvasRenderingContext2D, size: number, stroke: Stroke) {
  setPen(ctx, stroke);
  let last: UV | null = null;
  for (let i = 0; i < stroke.points.length; i += 2) {
    const point = { u: stroke.points[i]!, v: stroke.points[i + 1]! };
    if (Number.isNaN(point.u)) {
      last = null;
      continue;
    }
    if (!last || !drawSegment(ctx, size, last, point)) drawDot(ctx, size, point);
    last = point;
  }
}
