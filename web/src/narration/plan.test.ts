import { describe, expect, it } from 'vitest';
import { planNarration, sceneTime, videoCues } from './plan';

const cues = [
  { start: 1, end: 3, text: 'fits' },
  { start: 4, end: 6, text: 'runs over by one' },
  { start: 7, end: 9, text: 'fits too' },
];

describe('planNarration', () => {
  it('holds the scene where a voice runs past its cue', () => {
    const plan = planNarration(cues, [1.5, 3, 2], 0, 10);
    expect(plan.holds).toEqual([{ at: 6, length: 1 }]);
    expect(plan.duration).toBe(11);
    expect(videoCues(plan)).toEqual([
      { start: 1, end: 3, text: 'fits' },
      { start: 4, end: 7, text: 'runs over by one' },
      { start: 8, end: 10, text: 'fits too' },
    ]);
  });

  it('maps video time to scene time, frozen during holds', () => {
    const plan = planNarration(cues, [1.5, 3, 2], 0, 10);
    expect(sceneTime(plan, 5)).toBe(5);
    expect(sceneTime(plan, 6)).toBe(6);
    expect(sceneTime(plan, 6.5)).toBe(6);
    expect(sceneTime(plan, 7)).toBe(6);
    expect(sceneTime(plan, 8)).toBe(7);
    expect(sceneTime(plan, 11)).toBe(10);
  });

  it('keeps only cues starting inside the range, on the range clock', () => {
    const plan = planNarration(cues, [1.5, 3, 2], 2, 5);
    expect(plan.cues.map((c) => c.text)).toEqual(['runs over by one']);
    // The range ends mid-cue, so the scene holds at its end for the rest of the voice.
    expect(plan.holds).toEqual([{ at: 5, length: 2 }]);
    expect(videoCues(plan)).toEqual([{ start: 2, end: 5, text: 'runs over by one' }]);
    expect(plan.duration).toBe(5);
    expect(sceneTime(plan, 4)).toBe(5);
  });
});
