// What the hover tooltip says about the point under the pointer.
import type { PickEvent } from '../../engine/messages';
import type { SceneCallout, SceneLabel, SceneShape } from '../../engine/types';
import type { HoverDetails } from './callouts';

/** UV distance within which a label counts as the hovered annotation. */
const labelReach = 0.06;
/** Fraction of the shape's size within which a callout anchor counts as hovered. */
const calloutReach = 0.15;

/** The tooltip for a hovered point and the annotation it emphasises. */
export interface HoverResult {
  tooltip: HoverDetails;
  /** Index of the hovered script label, if any. */
  label: number | null;
  /** Index of the hovered callout, if any. */
  callout: number | null;
}

/** The shape owning `triangle`; shapes are in mesh order. */
export function shapeAt(shapes: readonly SceneShape[], triangle: number): SceneShape | null {
  let lo = 0;
  let hi = shapes.length - 1;
  while (lo <= hi) {
    const mid = (lo + hi) >> 1;
    const shape = shapes[mid]!;
    if (triangle < shape.firstTriangle) hi = mid - 1;
    else if (triangle >= shape.firstTriangle + shape.triangleCount) lo = mid + 1;
    else return shape;
  }
  return null;
}

/** UV distance on a surface that may close on itself in `u`. */
function uvDistance(a: { u: number; v: number }, b: { u: number; v: number }): number {
  const du = Math.abs(a.u - b.u) % 1;
  return Math.hypot(Math.min(du, 1 - du), a.v - b.v);
}

const fixed = (x: number) => Number(x.toFixed(3)).toString();

/** What to show for a hover pick at `pointer`; null when the pointer is off the model. */
export function describeHover(
  pick: PickEvent,
  pointer: { x: number; y: number },
  shapes: readonly SceneShape[],
  labels: readonly SceneLabel[],
  callouts: readonly SceneCallout[],
): HoverResult | null {
  const { uv, position } = pick;
  if (!uv || !position) return null;
  const shape = shapeAt(shapes, pick.triangle);

  let label: number | null = null;
  let best = labelReach;
  labels.forEach((candidate, index) => {
    const d = uvDistance(candidate, uv);
    if (d < best) [best, label] = [d, index];
  });

  let callout: number | null = null;
  if (label === null) {
    const size = shape ? Math.hypot(...shape.max.map((m, i) => m - shape.min[i]!)) : 1;
    let nearest = calloutReach * size;
    callouts.forEach((candidate, index) => {
      const d = Math.hypot(...candidate.anchor.map((a, i) => a - position[i]!));
      if (d < nearest) [nearest, callout] = [d, index];
    });
  }

  const title = !shape ? 'model' : shape.name === shape.kind ? shape.kind : `${shape.name} (${shape.kind})`;
  const lines = [
    ...(shape?.dimensions.length ? [shape.dimensions.map((d) => `${d.name} = ${fixed(d.value)}`).join(' · ')] : []),
    `uv ${fixed(uv.u)}, ${fixed(uv.v)}`,
    `xyz ${position.map(fixed).join(', ')}`,
  ];
  const note = label !== null ? labels[label]!.text : callout !== null ? callouts[callout]!.text : null;
  return { tooltip: { x: pointer.x, y: pointer.y, title, lines, note }, label, callout };
}
