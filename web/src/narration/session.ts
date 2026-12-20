// The narration of whatever scene the shared engine shows: its cues from the
// project's `narration.vtt`, spoken by the Piper voice through Web Audio.
import type { Engine } from '../engine/types';
import { Narrator, type AudioOut, type NarratorState, type Speech } from './narrator';
import { narrationSettings, voiceChoice } from './settings';
import { sharedVoice, type Voice, type VoiceAudio, type VoiceStatus } from './voice';
import { parseNarration, type NarrationCue } from './vtt';

type Spoken = VoiceAudio & Speech;

/** Web Audio output on one lazily created AudioContext. */
class WebAudioOut implements AudioOut<Spoken> {
  private context: AudioContext | null = null;

  /** The context, created (or resumed) on first use; browsers may hold it until a user gesture. */
  get audio(): AudioContext {
    this.context ??= new AudioContext({ latencyHint: 'interactive' });
    if (this.context.state === 'suspended') void this.context.resume();
    return this.context;
  }

  now = () => this.audio.currentTime;

  play(speech: Spoken, at: number, ended: () => void) {
    const context = this.audio;
    const buffer = context.createBuffer(1, speech.samples.length, speech.sampleRate);
    buffer.copyToChannel(speech.samples as Float32Array<ArrayBuffer>, 0);
    const source = context.createBufferSource();
    source.buffer = buffer;
    source.connect(context.destination);
    source.onended = ended;
    source.start(at);
    return {
      stop() {
        source.onended = null;
        source.stop();
      },
    };
  }

  wake(at: number, callback: () => void) {
    const timer = setTimeout(callback, Math.max(0, (at - this.now()) * 1000));
    return () => clearTimeout(timer);
  }
}

/** What narrated views render: the cues and the narrator's and voice's state. */
export interface NarrationView {
  cues: NarrationCue[];
  narrator: NarratorState;
  voice: VoiceStatus;
}

/** The narration bound to one engine; see `narrationFor`. */
export class NarrationSession {
  private source: string | null = null;
  private cues: NarrationCue[] = [];
  /** The voice the spoken cues were made with (speaker and pitch). */
  private voiceKey = '';
  private readonly narrator: Narrator<Spoken>;
  private view: NarrationView;
  private readonly listeners = new Set<() => void>();
  /** The audio output, for tests that compare its clock with the engine's. */
  readonly out = new WebAudioOut();

  constructor(
    private readonly engine: Engine,
    private readonly voice: Voice,
  ) {
    this.narrator = new Narrator<Spoken>(engine, this.out, (texts, rate, signal) =>
      voice.speak(texts, voiceChoice(narrationSettings.get()), rate, signal),
    );
    this.view = { cues: [], narrator: this.narrator.getState(), voice: voice.getStatus() };
    engine.subscribe(() => this.follow());
    narrationSettings.subscribe(() => this.follow());
    this.narrator.subscribe(() => this.publish());
    voice.subscribe(() => this.publish());
    this.follow();
  }

  getView = () => this.view;

  subscribe = (listener: () => void) => {
    this.listeners.add(listener);
    return () => {
      this.listeners.delete(listener);
    };
  };

  private follow() {
    const { narration, playing } = this.engine.getState();
    if (narration !== this.source) {
      this.source = narration;
      this.cues = narration === null ? [] : parseNarration(narration).cues;
      this.narrator.setCues(this.cues);
    }
    const settings = narrationSettings.get();
    const voiceKey = JSON.stringify(voiceChoice(settings));
    if (voiceKey !== this.voiceKey) {
      this.voiceKey = voiceKey;
      this.narrator.setCues(this.cues);
    }
    const voiced = !settings.muted && this.cues.length > 0;
    // Created inside the click that started playback, so the browser lets it play.
    if (voiced && playing) void this.out.audio;
    this.narrator.setVoice(voiced, settings.speed);
    this.publish();
  }

  private publish() {
    const narrator = this.narrator.getState();
    const voice = this.voice.getStatus();
    const v = this.view;
    if (v.cues === this.cues && v.narrator === narrator && v.voice === voice) return;
    this.view = { cues: this.cues, narrator, voice };
    this.listeners.forEach((listener) => listener());
  }
}

const sessions = new WeakMap<Engine, NarrationSession>();

/** The narration of `engine`'s scene, created on first use; the voice model loads only once a narrated scene plays. */
export function narrationFor(engine: Engine): NarrationSession {
  let session = sessions.get(engine);
  if (!session) {
    session = new NarrationSession(engine, sharedVoice());
    sessions.set(engine, session);
  }
  return session;
}
