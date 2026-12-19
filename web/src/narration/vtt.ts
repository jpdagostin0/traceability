// A chapter's narration: `narration.vtt`, WebVTT cues on the scene's
// timeline, spoken by the text-to-speech voice and shown as subtitles.
import { WebVTTParser } from 'webvtt-parser';

/** One narration cue: seconds on the scene timeline and the words spoken. */
export interface NarrationCue {
  start: number;
  end: number;
  text: string;
}

/** Most words per second a cue may hold: the voice speaks about 3.5. */
export const maxWordsPerSecond = 3;

/** Longest cue text, so a subtitle fits in two lines. */
export const maxCueLength = 200;

export const wordCount = (text: string) => text.split(/\s+/).filter(Boolean).length;

/** The cues of a `narration.vtt`, and what is wrong with it. */
export function parseNarration(source: string): { cues: NarrationCue[]; problems: string[] } {
  const tree = new WebVTTParser().parse(source, 'subtitles');
  const problems = tree.errors.map((e) => `line ${e.line}: ${e.message}`);
  const cues = tree.cues.map((c) => ({ start: c.startTime, end: c.endTime, text: c.text.replace(/\s+/g, ' ').trim() }));
  cues.forEach((cue, i) => {
    const at = `cue ${i + 1} (${cue.start}s)`;
    if (!cue.text) problems.push(`${at}: no text`);
    if (/[\\$<>{}^_]/.test(cue.text)) problems.push(`${at}: write maths as words, not TeX or markup`);
    if (cue.text.length > maxCueLength) problems.push(`${at}: ${cue.text.length} characters, at most ${maxCueLength}`);
    const rate = wordCount(cue.text) / (cue.end - cue.start);
    if (rate > maxWordsPerSecond) problems.push(`${at}: ${rate.toFixed(1)} words per second, at most ${maxWordsPerSecond}`);
    const next = cues[i + 1];
    if (next && next.start < cue.end) problems.push(`${at}: overlaps the next cue`);
  });
  return { cues, problems };
}
