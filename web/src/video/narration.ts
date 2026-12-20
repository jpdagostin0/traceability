// The narration's side of a video render: every utterance synthesised up
// front, laid out with holds (`narration/plan.ts`) and mixed into one audio track.
import { utterancePause } from '../narration/narrator';
import { planNarration, type NarrationPlan, type SpokenUtterance } from '../narration/plan';
import { utterances } from '../narration/utterance';
import type { VoiceAudio } from '../narration/voice';
import type { NarrationCue } from '../narration/vtt';

/** What a render needs to narrate: the cues and a voice. */
export interface VideoNarration {
  cues: NarrationCue[];
  /** The listener's speed setting: every utterance is spoken at it, as when playing. */
  speed: number;
  speak(texts: string[], rate: number, signal: AbortSignal): Promise<VoiceAudio>;
}

/** Sample rate of the mixed track: what Opus and AAC encoders take. */
export const mixRate = 48000;

/** The plan of `[start, end)` and the speech of each utterance in it (by the plan's voice index). */
export async function synthesise(
  narration: VideoNarration,
  start: number,
  end: number,
  signal: AbortSignal,
  onCue: (done: number, total: number) => void,
): Promise<{ plan: NarrationPlan; speech: Map<number, VoiceAudio> }> {
  const { cues, speed } = narration;
  const groups = utterances(cues);
  const wanted = groups.flatMap((group, i) => (cues[group.first].start >= start && cues[group.first].start < end ? [i] : []));
  const speech = new Map<number, VoiceAudio>();
  for (const [n, i] of wanted.entries()) {
    onCue(n, wanted.length);
    const { first, last } = groups[i];
    speech.set(i, await narration.speak(cues.slice(first, last + 1).map((cue) => cue.text), speed, signal));
  }
  onCue(wanted.length, wanted.length);
  const spoken: SpokenUtterance[] = groups.map((group, i) => {
    const audio = speech.get(i);
    return { ...group, duration: audio?.duration ?? 0, marks: audio?.marks ?? [] };
  });
  return { plan: planNarration(cues, spoken, start, end, utterancePause / speed), speech };
}

/** One mono track of the plan's length with each utterance's speech at its place. */
export async function mixSpeech(plan: NarrationPlan, speech: Map<number, VoiceAudio>): Promise<AudioBuffer> {
  const length = Math.max(1, Math.ceil(plan.duration * mixRate));
  const context = new OfflineAudioContext(1, length, mixRate);
  for (const placed of plan.voices) {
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
