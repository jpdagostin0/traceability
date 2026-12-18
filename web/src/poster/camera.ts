// The view's camera for a poster: field of view, projection and the framing
// the view picks without a camera, as crates/view/src/{style,camera}.rs do.
import type { CameraPose } from '../engine/types';
import { project, type CameraFrame, type ScreenPoint } from '../viewport/overlay/projection';
import type { PosterMesh, PosterStyle } from './frame';

/** Vertical field of view of the perspective camera (`style::FOV`). */
export const viewFov = Math.PI / 4;
/** Default framing angles and margin (`camera.rs` `YAW`, `PITCH`, `FRAME_MARGIN`). */
const frameYaw = 0.6;
const framePitch = 0.45;
const frameMargin = 1.15;
const maxPitch = 1.55;
const emptySceneRadius = 2;
/** Bevy's perspective near plane: nearer triangles are clipped. */
export const nearPlane = 0.1;

/** `Style::fov`: the vertical field of view on a canvas of `aspect`, widened to keep `frameAspect` whole. */
export function fieldOfView(aspect: number, frameAspect: number | null): number {
  const widen = frameAspect !== null && aspect > 0 ? Math.max(frameAspect / aspect, 1) : 1;
  return 2 * Math.atan(Math.tan(viewFov / 2) * widen);
}

type Sphere = { center: [number, number, number]; radius: number };

/** `Geometry::bounds`: the sphere around the box of the mesh's vertices. */
function bounds(mesh: PosterMesh): Sphere | null {
  const p = mesh.positions;
  if (p.length === 0) return null;
  const min = [p[0]!, p[1]!, p[2]!];
  const max = [...min];
  for (let i = 0; i < p.length; i += 3) {
    for (let axis = 0; axis < 3; axis++) {
      min[axis] = Math.min(min[axis]!, p[i + axis]!);
      max[axis] = Math.max(max[axis]!, p[i + axis]!);
    }
  }
  const center = min.map((m, axis) => (m + max[axis]!) / 2) as [number, number, number];
  return { center, radius: Math.hypot(max[0]! - min[0]!, max[1]! - min[1]!, max[2]! - min[2]!) / 2 };
}

/** `model::union`: a sphere around both spheres. */
function union(a: Sphere | null, b: Sphere | null): Sphere | null {
  if (!a || !b) return a ?? b;
  const d = Math.hypot(...([0, 1, 2].map((i) => b.center[i]! - a.center[i]!) as [number, number, number]));
  if (d + b.radius <= a.radius) return a;
  if (d + a.radius <= b.radius) return b;
  const r = (d + a.radius + b.radius) / 2;
  const t = d > 0 ? (r - a.radius) / d : 0;
  return { center: a.center.map((c, i) => c + (b.center[i]! - c) * t) as [number, number, number], radius: r };
}

/**
 * The pose `camera::frame_model` eases to when the view frames the model:
 * the default three-quarter angle (straight on when orbiting is off), far
 * enough back that the bounding sphere fits the narrower half-angle.
 */
export function framingPose(model: PosterMesh, drawing: PosterMesh, style: PosterStyle, aspect: number): CameraPose {
  const sphere = union(bounds(model), bounds(drawing)) ?? { center: [0, 0, 0], radius: emptySceneRadius };
  const vertical = fieldOfView(aspect, style.frameAspect) / 2;
  const half = Math.min(vertical, Math.atan(Math.tan(vertical) * aspect));
  const [yaw, pitch] = style.orbit ? [frameYaw, framePitch] : [0, 0];
  return {
    focus: sphere.center,
    yaw,
    pitch: Math.min(maxPitch, Math.max(-maxPitch, pitch)),
    radius: (Math.max(sphere.radius, 0.01) / Math.sin(half)) * frameMargin,
  };
}

/** A camera ready to project points onto a `width` x `height` picture. */
export interface PosterCamera {
  frame: CameraFrame;
  width: number;
  height: number;
  /** The eye position (orthographic: on the far side of the clip volume, as the view places it). */
  eye: [number, number, number];
  /** Unit vector from the focus towards the eye. */
  back: [number, number, number];
  project(point: readonly [number, number, number]): ScreenPoint | null;
}

/** The camera at `pose` for a `width` x `height` picture of a frame with `style`. */
export function posterCamera(pose: CameraPose, style: PosterStyle, width: number, height: number): PosterCamera {
  const frame: CameraFrame = { pose, fov: fieldOfView(width / Math.max(height, 1), style.frameAspect), orthographic: style.orthographic };
  const { yaw, pitch, radius, focus } = pose;
  const back: [number, number, number] = [Math.sin(yaw) * Math.cos(pitch), Math.sin(pitch), Math.cos(yaw) * Math.cos(pitch)];
  const distance = style.orthographic ? 500 : radius;
  const eye = focus.map((f, i) => f + back[i]! * distance) as [number, number, number];
  return { frame, width, height, eye, back, project: (point) => project(frame, point as [number, number, number], width, height) };
}
