import { describe, expect, it } from 'vitest';
import { followTarget, lead, monotonic, passageIndex, passageRanges, questionStop, reachedStop, shouldScroll, type Passage } from './follow';

const passages: Passage[] = [
  { time: 10, top: 100, bottom: 400 },
  { time: 60, top: 400, bottom: 2400 },
  { time: 200, top: 2400, bottom: 2600 },
];
const geometry = { viewport: 840, inset: 40, max: 5000 };

describe('passageIndex', () => {
  it('finds the last passage started', () => {
    expect(passageIndex(passages, 0)).toBe(-1);
    expect(passageIndex(passages, 10)).toBe(0);
    expect(passageIndex(passages, 59.9)).toBe(0);
    expect(passageIndex(passages, 60)).toBe(1);
    expect(passageIndex(passages, 999)).toBe(2);
    expect(passageIndex([], 5)).toBe(-1);
  });
});

describe('followTarget', () => {
  const visible = geometry.viewport - geometry.inset;

  it('stays at the top before the first passage', () => {
    expect(followTarget(passages, 3, 300, geometry)).toBe(0);
  });

  it('puts a short passage just under the head bar', () => {
    const expected = Math.round(100 - geometry.inset - visible * lead);
    expect(followTarget(passages, 10, 300, geometry)).toBe(Math.max(0, expected));
    // A passage that fits does not move while it plays.
    expect(followTarget(passages, 50, 300, geometry)).toBe(followTarget(passages, 10, 300, geometry));
  });

  it('scrolls through a tall passage in step with the scene', () => {
    const start = followTarget(passages, 60, 300, geometry);
    const middle = followTarget(passages, 130, 300, geometry);
    const end = followTarget(passages, 199.99, 300, geometry);
    expect(start).toBe(Math.round(400 - geometry.inset - visible * lead));
    expect(middle).toBeGreaterThan(start);
    expect(end).toBeGreaterThan(middle);
    // At its end the passage's bottom is in view.
    expect(end + geometry.viewport).toBeGreaterThanOrEqual(2400);
  });

  it('uses the scene end after the last passage and clamps to the scroll range', () => {
    expect(followTarget(passages, 250, 300, { ...geometry, max: 1000 })).toBe(1000);
    expect(followTarget(passages, 250, 300, geometry)).toBe(Math.round(2400 - geometry.inset - visible * lead));
  });
});

describe('monotonic', () => {
  it('drops unknown and backward anchors', () => {
    const kept = monotonic([
      { time: 5, id: 'a' },
      { time: null, id: 'b' },
      { time: 30, id: 'c' },
      { time: 12, id: 'recap' },
      { time: 30, id: 'd' },
      { time: 40, id: 'e' },
    ]);
    expect(kept.map((a) => a.id)).toEqual(['a', 'c', 'd', 'e']);
  });
});

describe('reachedStop', () => {
  const stops = [60, 200];

  it('stops when playback crosses a question', () => {
    expect(reachedStop(stops, 59.98, 60.01)).toBe(60);
    expect(reachedStop(stops, 59.5, 60)).toBe(60);
    expect(reachedStop(stops, 60, 60.02)).toBeNull();
    expect(reachedStop(stops, 30, 30.02)).toBeNull();
  });

  it('ignores seeks and going backwards', () => {
    expect(reachedStop(stops, 10, 100)).toBeNull();
    expect(reachedStop(stops, 61, 59)).toBeNull();
  });
});

describe('shouldScroll', () => {
  it('skips small moves', () => {
    expect(shouldScroll(100, 110)).toBe(false);
    expect(shouldScroll(100, 140)).toBe(true);
  });
});

describe('passageRanges', () => {
  const starts = [
    { start: 2, time: 10 },
    { start: 6, time: 60 },
    { start: 12, time: 200 },
  ];

  it('ends a passage at the next anchor without uncovered headings', () => {
    expect(passageRanges(starts, [], 20).map((p) => p.end)).toEqual([6, 12, 20]);
  });

  it('ends a passage at a heading without an anchor, leaving the text after it uncovered', () => {
    // A proof subsection at block 4 and an exercise set at block 15.
    expect(passageRanges(starts, [0, 4, 6, 15], 20).map((p) => [p.start, p.end])).toEqual([
      [2, 4],
      [6, 12],
      [12, 15],
    ]);
  });
});

describe('questionStop', () => {
  const passages = [
    { start: 2, time: 10 },
    { start: 6, time: 60 },
    { start: 12, time: 200 },
  ];

  it('stops when the video moves on to the next passage after the question', () => {
    expect(questionStop(passages, 3)).toBe(60);
    // In uncovered text after passage 0 (blocks 4-5): still before passage 1.
    expect(questionStop(passages, 5)).toBe(60);
    expect(questionStop(passages, 6)).toBe(200);
  });

  it('never stops before the first passage or after the last', () => {
    expect(questionStop(passages, 1)).toBeNull();
    expect(questionStop(passages, 14)).toBeNull();
    expect(questionStop([], 3)).toBeNull();
  });
});
