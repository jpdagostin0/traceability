import { describe, expect, it } from 'vitest';
import { adaptedWordsPerSecond, parseNarration } from './vtt';

const vtt = (...cues: string[]) => ['WEBVTT', ...cues].join('\n\n') + '\n';

describe('parseNarration', () => {
  it('reads cues in seconds with their text', () => {
    const { cues, problems } = parseNarration(vtt('00:01.000 --> 00:04.000\nA circle of radius r.', '00:04.500 --> 00:08.000\nIts area is pi\nr squared.'));
    expect(problems).toEqual([]);
    expect(cues).toEqual([
      { start: 1, end: 4, text: 'A circle of radius r.' },
      { start: 4.5, end: 8, text: 'Its area is pi r squared.' },
    ]);
  });

  it('rejects overlaps, crowded cues, TeX and bad timings', () => {
    const { problems } = parseNarration(
      vtt(
        '00:00.000 --> 00:02.000\none two three four five six seven',
        '00:01.500 --> 00:05.000\nThe area is $\\pi r^2$.',
        '00:06.000 --> 00:05.000\nBackwards.',
      ),
    );
    expect(problems.join('\n')).toMatch(/words per second/);
    expect(problems.join('\n')).toMatch(/overlaps/);
    expect(problems.join('\n')).toMatch(/maths as words/);
    expect(problems.join('\n')).toMatch(/not greater than start/);
  });

  it('takes a higher rate limit for adapted narration', () => {
    const fast = vtt('00:00.000 --> 00:02.000\none two three four five six seven eight');
    expect(parseNarration(fast).problems.join('\n')).toMatch(/at most 3$/);
    expect(parseNarration(fast, adaptedWordsPerSecond).problems).toEqual([]);
  });
});
