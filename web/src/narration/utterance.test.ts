import { describe, expect, it } from 'vitest';
import { clauses, endsSentence, sentences, utterances } from './utterance';

const cue = (start: number, end: number, text: string) => ({ start, end, text });

describe('utterances', () => {
  it('joins cues that continue a sentence and keeps whole sentences apart', () => {
    const cues = [
      cue(14.68, 22.032, 'if you were an early mathematician, drawing out the right diagrams,'),
      cue(22.032, 26, 'does it feel reasonable that you could have stumbled across these truths yourself?'),
      cue(26.9, 38.5, 'In this initial video, I want to show you something.'),
      cue(39.6, 43.4, 'Maybe you know that this is pi times its radius squared, but why?'),
    ];
    expect(utterances(cues)).toEqual([
      { first: 0, last: 1 },
      { first: 2, last: 2 },
      { first: 3, last: 3 },
    ]);
  });

  it('does not join across a long silence or more than four cues', () => {
    expect(utterances([cue(0, 2, 'and so'), cue(4, 6, 'on.')])).toEqual([
      { first: 0, last: 0 },
      { first: 1, last: 1 },
    ]);
    const run = Array.from({ length: 6 }, (_, i) => cue(i, i + 1, 'and'));
    expect(utterances(run)).toEqual([
      { first: 0, last: 3 },
      { first: 4, last: 5 },
    ]);
  });

  it('knows sentence ends, closing quotes included', () => {
    expect(endsSentence('Grant here.')).toBe(true);
    expect(endsSentence('he said "why?"')).toBe(true);
    expect(endsSentence('the right diagrams,')).toBe(false);
    expect(endsSentence('three')).toBe(false);
  });
});

describe('clauses', () => {
  it('splits at clause marks, keeps numbers and abbreviations whole, and carries a sentence across segments', () => {
    expect(clauses(['Hey everyone, Grant here.', 'It is 3.5 times bigger, e.g. here', 'and there!'])).toEqual([
      { text: 'Hey everyone', mark: ',', segment: 0 },
      { text: 'Grant here', mark: '.', segment: 0 },
      { text: 'It is 3.5 times bigger', mark: ',', segment: 1 },
      { text: 'e.g. here', mark: '', segment: 1 },
      { text: 'and there', mark: '!', segment: 2 },
    ]);
  });

  it('reduces runs of marks to the strongest', () => {
    expect(clauses(['Really?! Wait... no.']).map((c) => c.mark)).toEqual(['?', '.', '.']);
  });
});

describe('sentences', () => {
  it('builds Piper sentences: clause marks as phonemes, a space after inner marks, a sentence per full stop', () => {
    const pieces = clauses(['Hi there, you.', 'Next one', 'goes on.']).map((c) => ({ ...c, phonemes: Array.from(c.text.toLowerCase()) }));
    const out = sentences(pieces);
    expect(out.map((s) => s.phonemes.join(''))).toEqual(['hi there, you.', 'next one goes on.']);
    // Where each segment's words begin: segment 2 starts inside the second sentence.
    expect(out[0].starts).toEqual([[0, 0]]);
    expect(out[1].starts).toEqual([
      [1, 0],
      [2, 9],
    ]);
  });

  it('keeps an unfinished last sentence', () => {
    const pieces = clauses(['and then']).map((c) => ({ ...c, phonemes: Array.from(c.text) }));
    expect(sentences(pieces).map((s) => s.phonemes.join(''))).toEqual(['and then']);
  });
});
