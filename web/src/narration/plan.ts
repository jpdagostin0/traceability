// A narrated video's timeline: the scene's own seconds stretched by holds
// (the scene freezes while a voice runs past its cue), so picture, voice and
// subtitles stay together in an exported file. Speech comes in utterances
// (`utterance.ts`): cues that continue a sentence are spoken as one.
import type { NarrationCue } from './vtt';

/** The scene stands still at scene time `at` for `length` seconds of video. */
export interface Hold {
  at: number;
  length: number;
}

/** A cue placed in the video: its scene times and its video times. */
export interface PlacedCue extends NarrationCue {
  /** Its index in the narration's cues. */
  index: number;
  /** Seconds of video while its subtitle shows: from when the voice says it. */
  videoStart: number;
  videoEnd: number;
}

/** An utterance's speech: cues `first..last` spoken as one, `marks` where each cue's words begin. */
export interface SpokenUtterance {
  first: number;
  last: number;
  duration: number;
  marks: number[];
}

/** Where an utterance's speech starts in the video. */
export interface PlacedVoice {
  /** Its index in the spoken utterances. */
  index: number;
  videoStart: number;
}

/** How a render of scene times `[start, end)` lays out with narration. */
export interface NarrationPlan {
  start: number;
  end: number;
  holds: Hold[];
  cues: PlacedCue[];
  voices: PlacedVoice[];
  /** Seconds of video. */
  duration: number;
}

/**
 * Lays out the utterances whose first cue starts in `[start, end)`, as the
 * live narration does: an utterance's voice starts at its first cue's start
 * (or `pause` seconds after the previous voice, if later), and the scene
 * holds at the end of each of its cues until the voice is past that cue.
 */
export function planNarration(cues: NarrationCue[], spoken: SpokenUtterance[], start: number, end: number, pause = 0): NarrationPlan {
  const holds: Hold[] = [];
  const placed: PlacedCue[] = [];
  const voices: PlacedVoice[] = [];
  let held = 0;
  let voiceEnd = -Infinity;
  spoken.forEach((utterance, index) => {
    const first = cues[utterance.first];
    if (first.start < start || first.start >= end) return;
    const voiceStart = Math.max(first.start - start + held, voiceEnd + pause);
    voiceEnd = voiceStart + utterance.duration;
    voices.push({ index, videoStart: voiceStart });
    for (let i = utterance.first; i <= utterance.last; i++) {
      const k = i - utterance.first;
      const said = voiceStart + (utterance.marks[k] ?? 0);
      const saidEnd = i < utterance.last ? voiceStart + (utterance.marks[k + 1] ?? utterance.duration) : voiceEnd;
      const stop = Math.min(cues[i].end, end);
      const length = Math.max(0, saidEnd - (stop - start + held));
      if (length > 1e-6) {
        holds.push({ at: stop, length });
        held += length;
      }
      const videoEnd = i < utterance.last ? saidEnd : Math.max(saidEnd, stop - start + held);
      placed.push({ ...cues[i], index: i, videoStart: said, videoEnd });
    }
  });
  return { start, end, holds, cues: placed, voices, duration: end - start + held };
}

/** The scene time shown at `t` seconds into the video. */
export function sceneTime(plan: NarrationPlan, t: number): number {
  let shift = 0;
  for (const hold of plan.holds) {
    const reached = hold.at - plan.start + shift;
    if (t < reached) break;
    if (t < reached + hold.length) return hold.at;
    shift += hold.length;
  }
  return plan.start + t - shift;
}

/** The placed cues as plain cues on the video's timeline, for its subtitle track and `.vtt`. */
export function videoCues(plan: NarrationPlan): NarrationCue[] {
  return plan.cues.map((cue) => ({ start: cue.videoStart, end: cue.videoEnd, text: cue.text }));
}