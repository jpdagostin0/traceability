import { describe, expect, it } from 'vitest';
import type { CameraPose } from '../engine/types';
import { fieldOfView, framingPose, posterCamera, viewFov } from './camera';
import type { PosterMesh, PosterStyle } from './frame';

const lit: PosterStyle = { orthographic: false, orbit: true, grid: true, background: null, flat: false, frameAspect: null };
const pose: CameraPose = { focus: [1, 2, 3], yaw: 0.6, pitch: 0.45, radius: 5 };

type Vec3 = [number, number, number];

/** Bevy's camera rotation `Quat::from_rotation_y(yaw) * Quat::from_rotation_x(-pitch)` applied to `v`, as matrices. */
function rotate(yaw: number, pitch: number, v: Vec3): Vec3 {
  const [cx, sx] = [Math.cos(-pitch), Math.sin(-pitch)];
  const x: Vec3 = [v[0], cx * v[1] - sx * v[2], sx * v[1] + cx * v[2]];
  const [cy, sy] = [Math.cos(yaw), Math.sin(yaw)];
  return [cy * x[0] + sy * x[2], x[1], -sy * x[0] + cy * x[2]];
}

const mesh = (positions: number[]): PosterMesh => ({
  positions: new Float32Array(positions),
  normals: new Float32Array(positions.length),
  uvs: new Float32Array((positions.length / 3) * 2),
  colors: new Float32Array((positions.length / 3) * 4),
  indices: new Uint32Array(),
  unlit: new Uint32Array(),
});

describe('posterCamera', () => {
  it('stands where Pose::transform puts the view camera', () => {
    const camera = posterCamera(pose, lit, 640, 360);
    const offset = rotate(pose.yaw, pose.pitch, [0, 0, pose.radius]);
    camera.eye.forEach((c, i) => expect(c).toBeCloseTo(pose.focus[i]! + offset[i]!, 5));
    const ortho = posterCamera(pose, { ...lit, orthographic: true }, 640, 360);
    // OrthographicProjection::default_3d: near 0, far 1000, camera halfway.
    const far = rotate(pose.yaw, pose.pitch, [0, 0, 500]);
    ortho.eye.forEach((c, i) => expect(c).toBeCloseTo(pose.focus[i]! + far[i]!, 3));
  });

  it('puts the focus in the middle and the frustum edges on the picture edges', () => {
    const camera = posterCamera(pose, lit, 640, 360);
    const centre = camera.project(pose.focus)!;
    expect(centre.x).toBeCloseTo(320, 6);
    expect(centre.y).toBeCloseTo(180, 6);
    expect(centre.depth).toBeCloseTo(pose.radius, 6);
    // The camera's up axis, half the visible height above the focus, is the top edge.
    const up = rotate(pose.yaw, pose.pitch, [0, 1, 0]);
    const half = pose.radius * Math.tan(viewFov / 2);
    const top = camera.project(pose.focus.map((f, i) => f + up[i]! * half) as Vec3)!;
    expect(top.x).toBeCloseTo(320, 6);
    expect(top.y).toBeCloseTo(0, 6);
    // Right axis: half the height times the aspect lands on the right edge.
    const right = rotate(pose.yaw, pose.pitch, [1, 0, 0]);
    const edge = camera.project(pose.focus.map((f, i) => f + right[i]! * half * (640 / 360)) as Vec3)!;
    expect(edge.x).toBeCloseTo(640, 6);
  });

  it('shows 2 radius tan(fov / 2) top to bottom when orthographic, at any depth', () => {
    const camera = posterCamera(pose, { ...lit, orthographic: true }, 400, 400);
    const up = rotate(pose.yaw, pose.pitch, [0, 1, 0]);
    const back = rotate(pose.yaw, pose.pitch, [0, 0, 1]);
    const half = pose.radius * Math.tan(viewFov / 2);
    for (const along of [0, 3, -2]) {
      const point = pose.focus.map((f, i) => f + up[i]! * half + back[i]! * along) as Vec3;
      expect(camera.project(point)!.y).toBeCloseTo(0, 5);
    }
  });
});

describe('fieldOfView', () => {
  it('is 45 degrees unless a wider frame must fit a narrower canvas', () => {
    expect(fieldOfView(16 / 9, null)).toBeCloseTo(Math.PI / 4, 9);
    expect(fieldOfView(16 / 9, 4 / 3)).toBeCloseTo(Math.PI / 4, 9);
    // A 16:9 frame on a square canvas: the tangent grows by 16/9.
    expect(Math.tan(fieldOfView(1, 16 / 9) / 2)).toBeCloseTo(Math.tan(Math.PI / 8) * (16 / 9), 9);
  });
});

describe('framingPose', () => {
  it('frames the bounding sphere from the default angle like frame_model', () => {
    const model = mesh([-1, -1, -1, 1, 1, 1]);
    const framed = framingPose(model, mesh([]), lit, 16 / 9);
    expect(framed.focus).toEqual([0, 0, 0]);
    expect([framed.yaw, framed.pitch]).toEqual([0.6, 0.45]);
    // Sphere radius sqrt(3), narrower half-angle the vertical one (22.5 degrees), margin 1.15.
    expect(framed.radius).toBeCloseTo((Math.sqrt(3) / Math.sin(Math.PI / 8)) * 1.15, 5);
    expect(framingPose(model, mesh([]), { ...lit, orbit: false }, 1)).toMatchObject({ yaw: 0, pitch: 0 });
  });

  it('frames model and drawing together and an empty scene at radius 2', () => {
    const framed = framingPose(mesh([0, 0, 0, 2, 0, 0]), mesh([4, 0, 0, 6, 0, 0]), lit, 1);
    expect(framed.focus[0]).toBeCloseTo(3, 5);
    expect(framingPose(mesh([]), mesh([]), lit, 1).radius).toBeCloseTo((2 / Math.sin(Math.PI / 8)) * 1.15, 5);
  });
});
