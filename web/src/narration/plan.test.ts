import { describe, expect, it } from 'vitest';
import { planNarration, sceneTime, videoCues, type SpokenUtterance } from './plan';

const cues = [
  { start: 1, end: 3, text: 'fits' },
  { start: 4, end: 6, text: 'runs over by one' },
  { start: 7, end: 9, text: 'fits too' },
];

/** One utterance per cue, lasting `seconds[i]`. */
const single = (seconds: number[]): SpokenUtterance[] => seconds.map((duration, i) => ({ first: i, last: i, duration, marks: [0] }));

describe('planNarration', () => {
  it('holds the scene where a voice runs past its cue', () => {
    const plan = planNarration(cues, single([1.5, 3, 2]), 0, 10);
    expect(plan.holds).toEqual([{ at: 6, length: 1 }]);
    expect(plan.duration).toBe(11);
    expect(videoCues(plan)).toEqual([
      { start: 1, end: 3, text: 'fits' },
      { start: 4, end: 7, text: 'runs over by one' },
      { start: 8, end: 10, text: 'fits too' },
    ]);
  });

  it('maps video time to scene time, frozen during holds', () => {
    const plan = planNarration(cues, single([1.5, 3, 2]), 0, 10);
    expect(sceneTime(plan, 5)).toBe(5);
    expect(sceneTime(plan, 6)).toBe(6);
    expect(sceneTime(plan, 6.5)).toBe(6);
    expect(sceneTime(plan, 7)).toBe(6);
    expect(sceneTime(plan, 8)).toBe(7);
    expect(sceneTime(plan, 11)).toBe(10);
  });

  it('keeps only cues starting inside the range, on the range clock', () => {
    const plan = planNarration(cues, single([1.5, 3, 2]), 2, 5);
    expect(plan.cues.map((c) => c.text)).toEqual(['runs over by one']);
    // The range ends mid-cue, so the scene holds at its end for the rest of the voice.
    expect(plan.holds).toEqual([{ at: 5, length: 2 }]);
    expect(videoCues(plan)).toEqual([{ start: 2, end: 5, text: 'runs over by one' }]);
    expect(plan.duration).toBe(5);
    expect(sceneTime(plan, 4)).toBe(5);
  });

  it('speaks a sentence split over cues once, holding at each cue the voice is still on', () => {
    const split = [
      { start: 1, end: 3, text: 'one two,' },
      { start: 3, end: 5, text: 'three.' },
      { start: 5, end: 7, text: 'four.' },
    ];
    const spoken = [
      { first: 0, last: 1, duration: 4.5, marks: [0, 2.5] },
      { first: 2, last: 2, duration: 1, marks: [0] },
    ];
    const plan = planNarration(split, spoken, 0, 10, 0.25);
    // The voice is on "one two," until 3.5: the scene waits half a second at 3.
    expect(plan.holds).toEqual([{ at: 3, length: 0.5 }]);
    // "four." would start at 5.5, right where the voice stops: it waits for the pause.
    expect(plan.voices).toEqual([
      { index: 0, videoStart: 1 },
      { index: 1, videoStart: 5.75 },
    ]);
    expect(videoCues(plan)).toEqual([
      { start: 1, end: 3.5, text: 'one two,' },
      { start: 3.5, end: 5.5, text: 'three.' },
      { start: 5.75, end: 7.5, text: 'four.' },
    ]);
    expect(plan.duration).toBe(10.5);
  });
});
