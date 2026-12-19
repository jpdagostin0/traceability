import { describe, expect, it } from 'vitest';
import { transcriptText, vttText, vttTime } from './transcript';
import { parseNarration } from './vtt';

const cues = [
  { start: 0.5, end: 4, text: 'A circle of radius R.' },
  { start: 61.25, end: 3725.5, text: 'Its area is pi R squared.' },
];

describe('transcript files', () => {
  it('writes WebVTT timestamps', () => {
    expect(vttTime(0.5)).toBe('00:00:00.500');
    expect(vttTime(3725.5)).toBe('01:02:05.500');
  });

  it('writes WebVTT that parses back to the same cues', () => {
    const { cues: back, problems } = parseNarration(vttText(cues));
    expect(problems).toEqual([]);
    expect(back).toEqual(cues);
  });

  it('writes the transcript as plain lines', () => {
    expect(transcriptText('Circles', cues)).toBe('Circles\n\nA circle of radius R.\nIts area is pi R squared.\n');
  });
});
