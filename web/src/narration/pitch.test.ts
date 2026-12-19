import { describe, expect, it } from 'vitest';
import { canReshape, grantPitch, pitchShape, speakerPitch } from './pitch';
import { curatedSpeakers } from './settings';

describe('pitch constants', () => {
  it('match the calibration of the default voice', () => {
    expect(grantPitch).toEqual({ medianHz: 127.9, rangeSt: 12.89 });
    expect(pitchShape(549, true)).toEqual({ speakerMedianHz: 132.2, targetMedianHz: 127.9, k: expect.closeTo(1.344, 3) });
  });

  it('cover only curated voices near the target, with plausible values', () => {
    const curated = new Set(curatedSpeakers.map((s) => s.id));
    expect(canReshape(curatedSpeakers[0].id)).toBe(true);
    for (const [id, { medianHz, rangeSt }] of Object.entries(speakerPitch)) {
      expect(curated.has(Number(id)), `speaker ${id}`).toBe(true);
      expect(Math.abs(12 * Math.log2(medianHz / grantPitch.medianHz))).toBeLessThan(4);
      expect(rangeSt).toBeGreaterThan(3);
      expect(rangeSt).toBeLessThan(20);
    }
  });

  it('apply only when on and calibrated', () => {
    expect(pitchShape(549, false)).toBeNull();
    expect(pitchShape(0, true)).toBeNull();
    expect(canReshape(0)).toBe(false);
  });
});
