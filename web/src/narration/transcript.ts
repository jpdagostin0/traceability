// Narration as files to download: a plain-text transcript and WebVTT.
import type { NarrationCue } from './vtt';

/** The narration as plain text: the title, then one line per cue. */
export function transcriptText(title: string, cues: NarrationCue[]): string {
  return [title, '', ...cues.map((cue) => cue.text), ''].join('\n');
}

/** `seconds` as a WebVTT timestamp, `hh:mm:ss.ttt`. */
export function vttTime(seconds: number): string {
  const ms = Math.max(0, Math.round(seconds * 1000));
  const h = Math.floor(ms / 3600000);
  const m = Math.floor(ms / 60000) % 60;
  const s = Math.floor(ms / 1000) % 60;
  const pad = (n: number, width = 2) => String(n).padStart(width, '0');
  return `${pad(h)}:${pad(m)}:${pad(s)}.${pad(ms % 1000, 3)}`;
}

/** The cues as a WebVTT file. */
export function vttText(cues: NarrationCue[]): string {
  return ['WEBVTT', '', ...cues.map((cue) => `${vttTime(cue.start)} --> ${vttTime(cue.end)}\n${cue.text}\n`)].join('\n');
}
