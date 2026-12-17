// The camera path of `t.camera`, mirroring crates/script/src/camera_path.rs:
// the view follows the poses the script stage sends with each frame, and
// stills and videos ask for the pose at a time here.
import type { CameraKeyframe, CameraPose } from './types';

/** Pitch stays this far short of straight up or down, where yaw is undefined. */
const pitchMargin = 1e-3;
/** The closest the camera may come to its focus. */
const minRadius = 1e-3;

/** `angle` wrapped into [-pi, pi). */
function wrap(angle: number): number {
  const turn = 2 * Math.PI;
  return angle - turn * Math.floor((angle + Math.PI) / turn);
}

/**
 * The pose at `time` along `keys` (sorted by time), or null without keys.
 * Each of focus, yaw, pitch and radius follows a cubic Hermite spline through
 * the keys with Catmull-Rom tangents; the end keys have zero tangents, so the
 * path eases in and out, and the end poses hold outside the keys. Yaw turns
 * the short way round between neighbouring keys.
 */
export function cameraAt(keys: readonly CameraKeyframe[], time: number): CameraPose | null {
  if (keys.length === 0) return null;
  const first = keys[0]!;
  const last = keys[keys.length - 1]!;
  if (keys.length === 1 || time <= first.time) return first.pose;
  if (time >= last.time) return last.pose;
  const i = keys.findIndex((key) => key.time > time) - 1;

  const yaws: number[] = [];
  keys.forEach((key, n) => yaws.push(n === 0 ? key.pose.yaw : yaws[n - 1]! + wrap(key.pose.yaw - keys[n - 1]!.pose.yaw)));

  const channel = (value: (n: number) => number) => hermite(keys, i, time, value);
  const limit = Math.PI / 2 - pitchMargin;
  return {
    focus: [0, 1, 2].map((axis) => channel((n) => keys[n]!.pose.focus[axis]!)) as [number, number, number],
    yaw: wrap(channel((n) => yaws[n]!)),
    pitch: Math.min(limit, Math.max(-limit, channel((n) => keys[n]!.pose.pitch))),
    radius: Math.max(minRadius, channel((n) => keys[n]!.pose.radius)),
  };
}

/** One channel of the spline on the segment from key `i` to key `i + 1`. */
function hermite(keys: readonly CameraKeyframe[], i: number, time: number, value: (n: number) => number): number {
  const t0 = keys[i]!.time;
  const h = keys[i + 1]!.time - t0;
  if (h <= 0) return value(i + 1);
  const s = (time - t0) / h;
  const tangent = (n: number) => {
    if (n === 0 || n === keys.length - 1) return 0;
    const span = keys[n + 1]!.time - keys[n - 1]!.time;
    return span > 0 ? (value(n + 1) - value(n - 1)) / span : 0;
  };
  const m0 = tangent(i) * h;
  const m1 = tangent(i + 1) * h;
  const s2 = s * s;
  const s3 = s2 * s;
  return (2 * s3 - 3 * s2 + 1) * value(i) + (s3 - 2 * s2 + s) * m0 + (-2 * s3 + 3 * s2) * value(i + 1) + (s3 - s2) * m1;
}
