// The narration's side of a video render: every cue synthesised up front,
// laid out with holds (`narration/plan.ts`) and mixed into one audio track.
import { fitRate } from '../narration/narrator';
import { planNarration, type NarrationPlan } from '../narration/plan';
import type { VoiceAudio } from '../narration/voice';
import type { NarrationCue } from '../narration/vtt';

/** What a render needs to narrate: the cues and a voice. */
export interface VideoNarration {
  cues: NarrationCue[];
  /** The listener's speed setting; cues are sped up from it to fit, as when playing. */
  speed: number;
  speak(text: string, rate: number, signal: AbortSignal): Promise<VoiceAudio>;
}

/** Sample rate of the mixed track: what Opus and AAC encoders take. */
export const mixRate = 48000;

/** The plan of `[start, end)` and the speech of each cue in it (by cue index). */
export async function synthesise(
  narration: VideoNarration,
  start: number,
  end: number,
  signal: AbortSignal,
  onCue: (done: number, total: number) => void,
): Promise<{ plan: NarrationPlan; speech: Map<number, VoiceAudio> }> {
  const { cues, speed } = narration;
  const wanted = cues.flatMap((cue, i) => (cue.start >= start && cue.start < end ? [i] : []));
  const speech = new Map<number, VoiceAudio>();
  for (const [n, i] of wanted.entries()) {
    onCue(n, wanted.length);
    const cue = cues[i];
    let audio = await narration.speak(cue.text, speed, signal);
    const rate = fitRate(audio.duration, cue.end - cue.start, speed);
    if (rate !== speed) audio = await narration.speak(cue.text, rate, signal);
    speech.set(i, audio);
  }
  onCue(wanted.length, wanted.length);
  const lengths = cues.map((_, i) => speech.get(i)?.duration ?? 0);
  return { plan: planNarration(cues, lengths, start, end), speech };
}

/** One mono track of the plan's length with each cue's speech at its place. */
export async function mixSpeech(plan: NarrationPlan, speech: Map<number, VoiceAudio>): Promise<AudioBuffer> {
  const length = Math.max(1, Math.ceil(plan.duration * mixRate));
  const context = new OfflineAudioContext(1, length, mixRate);
  for (const placed of plan.cues) {
    const audio = speech.get(placed.index);
    if (!audio) continue;
    const buffer = context.createBuffer(1, audio.samples.length, audio.sampleRate);
    buffer.copyToChannel(audio.samples as Float32Array<ArrayBuffer>, 0);
    const source = context.createBufferSource();
    source.buffer = buffer;
    source.connect(context.destination);
    source.start(placed.videoStart);
  }
  return context.startRendering();
}
