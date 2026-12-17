import { describe, expect, it } from 'vitest';
import type { SceneShape } from '../../engine/types';
import { shapeAt } from './hover';
import { project } from './projection';

const camera = { pose: { focus: [0, 0, 0] as [number, number, number], yaw: 0, pitch: 0, radius: 5 }, fov: Math.PI / 2 };

describe('projection', () => {
  it('puts the focus in the middle and up above it', () => {
    expect(project(camera, [0, 0, 0], 200, 100)).toMatchObject({ x: 100, y: 50, depth: 5 });
    const up = project(camera, [0, 5, 0], 200, 100)!;
    expect(up.x).toBeCloseTo(100);
    expect(up.y).toBeCloseTo(0);
    // Yaw 0 looks along -z, so +x is to the right.
    expect(project(camera, [1, 0, 0], 200, 100)!.x).toBeGreaterThan(100);
  });

  it('turns with yaw and pitch like the orbit camera', () => {
    const side = { ...camera, pose: { ...camera.pose, yaw: Math.PI / 2 } };
    // From +x, -z is to the right.
    expect(project(side, [0, 0, -1], 200, 100)!.x).toBeGreaterThan(100);
    const above = { ...camera, pose: { ...camera.pose, pitch: 1.2 } };
    // From above, +z (towards the old camera) is lower on screen.
    expect(project(above, [0, 0, 1], 200, 100)!.y).toBeGreaterThan(50);
  });

  it('keeps sizes constant with depth when orthographic', () => {
    // 2 * 5 * tan(pi / 4) = 10 units from top to bottom.
    const flat = { ...camera, orthographic: true };
    expect(project(flat, [0, 5, 0], 200, 100)!.y).toBeCloseTo(0);
    expect(project(flat, [0, 5, -40], 200, 100)!.y).toBeCloseTo(0);
    expect(project(flat, [10, 0, 0], 200, 100)!.x).toBeCloseTo(200);
  });

  it('hides points behind the camera', () => {
    expect(project(camera, [0, 0, 6], 200, 100)).toBeNull();
  });
});

describe('shapeAt', () => {
  const shape = (name: string, firstTriangle: number, triangleCount: number): SceneShape => ({
    kind: name,
    name,
    firstTriangle,
    triangleCount,
    dimensions: [],
    min: [0, 0, 0],
    max: [1, 1, 1],
    volume: 1,
  });
  const shapes = [shape('a', 0, 10), shape('b', 10, 5), shape('c', 15, 100)];

  it('finds the shape owning a triangle', () => {
    expect(shapeAt(shapes, 0)?.name).toBe('a');
    expect(shapeAt(shapes, 14)?.name).toBe('b');
    expect(shapeAt(shapes, 114)?.name).toBe('c');
    expect(shapeAt(shapes, 115)).toBeNull();
    expect(shapeAt(shapes, -1)).toBeNull();
  });
});
