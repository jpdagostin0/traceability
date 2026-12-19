// A narrated video's timeline: the scene's own seconds stretched by holds
// (the scene freezes while a voice runs past its cue), so picture, voice and
// subtitles stay together in an exported file.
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
  /** Seconds of video from the start of the render. */
  videoStart: number;
  videoEnd: number;
}

/** How a render of scene times `[start, end)` lays out with narration. */
export interface NarrationPlan {
  start: number;
  end: number;
  holds: Hold[];
  cues: PlacedCue[];
  /** Seconds of video. */
  duration: number;
}

/**
 * Lays out the cues starting in `[start, end)`, given each one's spoken
 * length (`speech[i]` for `cues[i]`): a cue's voice starts at its start
 * time, and the scene holds at its end until the voice is done, as the
 * live narration does.
 */
export function planNarration(cues: NarrationCue[], speech: number[], start: number, end: number): NarrationPlan {
  const holds: Hold[] = [];
  const placed: PlacedCue[] = [];
  let held = 0;
  cues.forEach((cue, i) => {
    if (cue.start < start || cue.start >= end) return;
    const voiceEnd = cue.start + speech[i];
    const stop = Math.min(cue.end, end);
    const length = Math.max(0, voiceEnd - stop);
    const videoStart = cue.start - start + held;
    if (length > 1e-6) {
      holds.push({ at: stop, length });
      held += length;
    }
    placed.push({ ...cue, index: i, videoStart, videoEnd: stop - start + held });
  });
  return { start, end, holds, cues: placed, duration: end - start + held };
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
