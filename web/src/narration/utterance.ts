// How narration text becomes speech the way a speaker says it: cues that
// continue a sentence are spoken as one utterance (`utterances`), and an
// utterance's text is split into clauses and sentences the way Piper's own
// frontend does (`clauses`, `sentences`): espeak drops punctuation, so the
// worker puts each clause's mark back as a phoneme (the model was trained
// with them, they shape intonation and pauses), runs each sentence on its
// own and joins sentences with a short silence.
import type { NarrationCue } from './vtt';

/** Seconds of silence between sentences of one utterance at speed 1, as Piper adds (its own edges add about 0.15 s). */
export const sentenceSilence = 0.2;

/** Cues spoken together: indices `first..last` of the narration's cues. */
export interface Utterance {
  first: number;
  last: number;
}

/** Text ending a sentence: `.`, `?` or `!`, maybe followed by a closing quote or bracket. */
const sentenceEnd = /[.?!…]["'”’)\]]*$/;
/** At most this many cues in one utterance (captions without full stops would chain forever). */
const maxUtteranceCues = 4;
/** A cue continues into the next only if the next starts within this many seconds. */
const maxJoinGap = 1;

/** Whether a cue's text ends a sentence. */
export const endsSentence = (text: string) => sentenceEnd.test(text.trim());

/**
 * Groups cues into utterances: a cue whose text stops mid-sentence (no
 * full stop, question or exclamation mark) is spoken together with the cues
 * that finish the sentence, so the voice doesn't end every caption line as
 * if it were a sentence.
 */
export function utterances(cues: NarrationCue[]): Utterance[] {
  const out: Utterance[] = [];
  let first = 0;
  cues.forEach((cue, i) => {
    const next = cues[i + 1];
    const joins = next !== undefined && !endsSentence(cue.text) && next.start - cue.end <= maxJoinGap && i - first + 1 < maxUtteranceCues;
    if (joins) return;
    out.push({ first, last: i });
    first = i + 1;
  });
  return out;
}

/** A clause of an utterance (or the part of one in a segment): its words and the mark that ends it. */
export interface Clause {
  text: string;
  /** Its closing mark (`,` `.` `?` `!` `:` `;`), or '' when the clause runs on into the next segment. */
  mark: string;
  /** Index of the segment (cue) it comes from. */
  segment: number;
}

/** Abbreviations whose full stop does not end a clause. */
const abbreviation = /(?:^|\s)(?:mr|mrs|ms|dr|st|vs|e\.g|i\.e|cf|approx)\.$/i;

/**
 * Splits the segments' text at clause punctuation followed by a space (so
 * "3.5" and "e.g." stay whole), keeping each clause's mark.
 */
export function clauses(segments: string[]): Clause[] {
  const out: Clause[] = [];
  segments.forEach((segment, index) => {
    const text = segment.replace(/\s+/g, ' ').trim();
    const pattern = /([.,;:?!…]+)["'”’)\]]*(?=\s|$)/g;
    let from = 0;
    let carry = '';
    for (let match = pattern.exec(text); match; match = pattern.exec(text)) {
      const end = match.index + match[0].length;
      const words = carry + text.slice(from, match.index);
      if (abbreviation.test(text.slice(0, end))) continue;
      from = end;
      carry = '';
      const marks = match[1];
      // "?!" and "..." keep their strongest mark; a bare ellipsis reads as a pause.
      const mark = /[?]/.test(marks) ? '?' : /!/.test(marks) ? '!' : /[.…]/.test(marks) ? '.' : marks[marks.length - 1];
      if (words.trim()) out.push({ text: words.trim(), mark, segment: index });
      else if (out.length > 0 && out[out.length - 1].segment === index) out[out.length - 1].mark = mark;
    }
    const rest = text.slice(from).trim();
    if (rest) out.push({ text: rest, mark: '', segment: index });
  });
  return out;
}

/** A sentence's phonemes and where each segment's words begin in them. */
export interface Sentence {
  phonemes: string[];
  /** `[segment, index into phonemes]` for each segment whose words start in this sentence. */
  starts: [number, number][];
}

/**
 * Joins phonemised clauses into sentences as Piper's frontend does: each
 * clause's phonemes, its mark, a space after a mark inside the sentence; a
 * `.`, `?` or `!` ends the sentence.
 */
export function sentences(pieces: (Clause & { phonemes: string[] })[]): Sentence[] {
  const out: Sentence[] = [];
  let current: Sentence = { phonemes: [], starts: [] };
  let started = -1;
  for (const piece of pieces) {
    if (piece.segment > started) {
      current.starts.push([piece.segment, current.phonemes.length]);
      started = piece.segment;
    }
    current.phonemes.push(...piece.phonemes);
    if (piece.mark) current.phonemes.push(piece.mark);
    if (piece.mark === '.' || piece.mark === '?' || piece.mark === '!') {
      out.push(current);
      current = { phonemes: [], starts: [] };
    } else current.phonemes.push(' ');
  }
  while (current.phonemes.at(-1) === ' ') current.phonemes.pop();
  if (current.phonemes.length > 0 || current.starts.length > 0) out.push(current);
  return out;
}
