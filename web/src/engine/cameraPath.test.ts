import { describe, expect, it } from 'vitest';
import { cameraAt } from './cameraPath';
import type { CameraKeyframe, CameraPose } from './types';

const pose = (yaw: number, radius = 6, focus: [number, number, number] = [0, 0, 0], pitch = 0.4): CameraPose => ({
  focus,
  yaw,
  pitch,
  radius,
});

const keys: CameraKeyframe[] = [
  { time: 1, pose: pose(0, 4, [0, 0, 0], 0) },
  { time: 3, pose: pose(1, 8, [2, 4, -2], 0.8) },
];

describe('cameraAt', () => {
  it('is null without keyframes', () => {
    expect(cameraAt([], 1)).toBeNull();
  });

  it('holds the end poses', () => {
    expect(cameraAt(keys, 0)).toEqual(keys[0]!.pose);
    expect(cameraAt(keys, 1)).toEqual(keys[0]!.pose);
    expect(cameraAt(keys, 3)).toEqual(keys[1]!.pose);
    expect(cameraAt(keys, 10)).toEqual(keys[1]!.pose);
  });

  it('eases in and out between two keys', () => {
    const middle = cameraAt(keys, 2)!;
    expect(middle.yaw).toBeCloseTo(0.5);
    expect(middle.radius).toBeCloseTo(6);
    expect(middle.pitch).toBeCloseTo(0.4);
    expect(middle.focus).toEqual([1, 2, -1]);
    // With zero end tangents the two-key spline is smoothstep.
    expect(cameraAt(keys, 1.5)!.radius).toBeCloseTo(4 + 4 * 0.15625);
  });

  it('passes through inner keys without stopping', () => {
    const three: CameraKeyframe[] = [
      { time: 0, pose: pose(0, 2) },
      { time: 1, pose: pose(0, 4) },
      { time: 2, pose: pose(0, 6) },
    ];
    expect(cameraAt(three, 1)!.radius).toBeCloseTo(4);
    const speed = (cameraAt(three, 1.01)!.radius - cameraAt(three, 0.99)!.radius) / 0.02;
    expect(speed).toBeGreaterThan(1.5);
  });

  it('matches the script stage spline', () => {
    // Same keys and time as crates/script/src/camera_path.rs would see.
    const four: CameraKeyframe[] = [
      { time: 0, pose: pose(0, 4, [0, 0, 0], 0) },
      { time: 1, pose: pose(1, 6, [0, 0, 0], 0.5) },
      { time: 3, pose: pose(2, 5, [0, 0, 0], -0.3) },
      { time: 4, pose: pose(0.5, 8, [0, 0, 0], 0.2) },
    ];
    for (const key of four) expect(cameraAt(four, key.time)!.radius).toBeCloseTo(key.pose.radius);
  });

  it('turns the short way round', () => {
    const across: CameraKeyframe[] = [
      { time: 0, pose: pose(3) },
      { time: 1, pose: pose(-3) },
    ];
    const yaw = cameraAt(across, 0.5)!.yaw;
    // Halfway from 3 to -3 through pi, not through 0.
    expect(Math.abs(Math.abs(yaw) - Math.PI)).toBeLessThan(1e-9);
  });
});
