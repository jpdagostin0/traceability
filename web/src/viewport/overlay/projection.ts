// Projects world points to overlay pixels the way the view's orbit camera does.
import type { CameraPose } from '../../engine/types';

type Vec3 = [number, number, number];

/** The interactive camera as the view last reported it. */
export interface CameraFrame {
  pose: CameraPose;
  /** Vertical field of view in radians. */
  fov: number;
}

/** A point on screen, in overlay pixels; `depth` is the distance in front of the camera. */
export interface ScreenPoint {
  x: number;
  y: number;
  depth: number;
}

/**
 * Projects `point` for a `width` x `height` overlay, or null behind the
 * camera. The camera sits at `focus + R (0, 0, radius)` with
 * `R = rotY(yaw) rotX(-pitch)` and looks down its `-z`, as in
 * crates/view/src/camera.rs.
 */
export function project(camera: CameraFrame, point: Vec3, width: number, height: number): ScreenPoint | null {
  const { focus, yaw, pitch, radius } = camera.pose;
  const [sy, cy] = [Math.sin(yaw), Math.cos(yaw)];
  const [sp, cp] = [Math.sin(-pitch), Math.cos(-pitch)];
  // Columns of R: the camera's right, up and back axes in world space.
  const right: Vec3 = [cy, 0, -sy];
  const up: Vec3 = [sy * sp, cp, cy * sp];
  const back: Vec3 = [sy * cp, -sp, cy * cp];
  const eye = focus.map((f, i) => f + back[i]! * radius) as Vec3;
  const d = point.map((p, i) => p - eye[i]!) as Vec3;
  const dot = (a: Vec3) => a[0] * d[0] + a[1] * d[1] + a[2] * d[2];
  const depth = -dot(back);
  if (depth <= 1e-4) return null;
  const f = 1 / Math.tan(camera.fov / 2);
  const aspect = width / Math.max(height, 1);
  const ndcX = (dot(right) * f) / (aspect * depth);
  const ndcY = (dot(up) * f) / depth;
  return { x: ((ndcX + 1) / 2) * width, y: ((1 - ndcY) / 2) * height, depth };
}
