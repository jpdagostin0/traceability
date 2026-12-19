// "Grant-like pitch": the narration voice's pitch moved to 3Blue1Brown's
// narrator's typical pitch and range. The Piper worker resynthesises each
// utterance with the WORLD vocoder (crates/voice) from a remapped F0 contour,
// keeping the words and timing: per voiced frame, in semitones,
//   st' = target median + (st - speaker median) * k.
// Constants are fixed per speaker (short cues give unstable statistics), all
// measured with WORLD's Harvest (60-400 Hz): the target over 150 s of the
// video, each speaker over the same six sentences.

/** The mapping the worker applies to one utterance. */
export interface PitchShape {
  speakerMedianHz: number;
  targetMedianHz: number;
  /** Range scale: the target's 10-90% range over the speaker's, in semitones. */
  k: number;
}

/** A voice's measured pitch: median F0 and the 10-90% percentile range. */
export interface PitchStats {
  medianHz: number;
  rangeSt: number;
}

/** 3Blue1Brown's narrator. */
export const grantPitch: PitchStats = { medianHz: 127.9, rangeSt: 12.89 };

/**
 * Calibrated speakers, by id: the curated voices whose median is within a
 * few semitones of the target. The higher voices (Iris 422 at 169 Hz, Maya
 * 266 at 187 Hz, June 172 at 210 Hz) would need a 5-9 semitone drop, which
 * WORLD does with the formants left in place: they keep their own pitch.
 */
export const speakerPitch: Readonly<Record<number, PitchStats>> = {
  549: { medianHz: 132.2, rangeSt: 9.59 },
  442: { medianHz: 129.4, rangeSt: 13.04 },
  758: { medianHz: 121.9, rangeSt: 9.93 },
  848: { medianHz: 115.6, rangeSt: 7.78 },
  253: { medianHz: 120.0, rangeSt: 11.01 },
};

/** Whether a speaker can take the Grant-like pitch. */
export const canReshape = (speaker: number) => speaker in speakerPitch;

/** The mapping for `speaker` when the setting is on and the speaker is calibrated, else none. */
export function pitchShape(speaker: number, on: boolean): PitchShape | null {
  const stats = speakerPitch[speaker];
  if (!on || !stats) return null;
  return { speakerMedianHz: stats.medianHz, targetMedianHz: grantPitch.medianHz, k: grantPitch.rangeSt / stats.rangeSt };
}
