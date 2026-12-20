import { describe, expect, it } from 'vitest';
import { sameView, stillKey, stillSize } from './stills';
import { resolveView } from './view';

describe('figure stills', () => {
  const size = stillSize(400);
  const scene = { focus: [0, 0, 0] as [number, number, number], yaw: 0, pitch: 0, radius: 9.66 };
  const playground = { focus: [0, 0, 0] as [number, number, number], yaw: 0.6, pitch: 0.45, radius: 6 };

  it('lets a still stand in only for the same time and camera', () => {
    const spec = resolveView({ time: 84, width: 0.8 }, scene);
    const key = stillKey(spec, size, 3);
    // A new scene revision or size: the old still is the same picture, dimmed.
    expect(sameView(stillKey(spec, size, 2), key)).toBe(true);
    expect(sameView(stillKey(spec, stillSize(800), 3), key)).toBe(true);
    // Taken with another scene's camera (the playground's, before the
    // reader's scene was shown): a tilted, clipped picture, never shown.
    const early = resolveView({ time: 84, width: 0.8 }, playground);
    expect(sameView(stillKey(early, size, 3), key)).toBe(false);
    expect(sameView(stillKey({ ...spec, time: 85 }, size, 3), key)).toBe(false);
  });
});
