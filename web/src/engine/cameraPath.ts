// The camera path of `t.camera`: poses eased between keyframes.
import type { CameraKeyframe, CameraPose } from './types';

const smoothstep = (s: number) => s * s * (3 - 2 * s);

/** `angle` wrapped into [-pi, pi), so a turn goes the short way round. */
function wrap(angle: number): number {
  const turn = 2 * Math.PI;
  return angle - turn * Math.floor((angle + Math.PI) / turn);
}

const mix = (a: number, b: number, s: number) => a + (b - a) * s;

/**
 * The pose at `time` along `keys` (sorted by time): smoothstep between
 * neighbours on yaw, pitch, radius and focus, yaw the short way round,
 * holding the end poses outside the keyframes. Null without keyframes.
 */
export function cameraAt(keys: readonly CameraKeyframe[], time: number): CameraPose | null {
  if (keys.length === 0) return null;
  const next = keys.findIndex((key) => key.time > time);
  if (next === -1) return keys[keys.length - 1].pose;
  if (next === 0) return keys[0].pose;
  const from = keys[next - 1];
  const to = keys[next];
  const s = smoothstep((time - from.time) / (to.time - from.time));
  const a = from.pose;
  const b = to.pose;
  return {
    focus: [mix(a.focus[0], b.focus[0], s), mix(a.focus[1], b.focus[1], s), mix(a.focus[2], b.focus[2], s)],
    yaw: wrap(a.yaw + wrap(b.yaw - a.yaw) * s),
    pitch: mix(a.pitch, b.pitch, s),
    radius: mix(a.radius, b.radius, s),
  };
}
