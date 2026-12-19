// Speaks a scene's narration in step with the engine's clock: synthesises
// cues ahead of the playhead, starts each one at its cue time, and holds the
// scene while a voice runs past its cue. Pure logic over injected clock,
// voice and audio output, so tests drive it with fakes.
import type { NarrationCue } from './vtt';

/** The part of the engine the narrator follows and holds. */
export interface NarrationClock {
  getState(): { time: number; playing: boolean };
  subscribe(listener: () => void): () => void;
  hold(at: number | null): void;
}

/** A cue's speech, ready to play: `duration` in seconds of audio. */
export interface Speech {
  duration: number;
}

/** Turns text into speech; `rate` > 1 speaks faster. Rejects with an AbortError when `signal` aborts. */
export type Synthesize<S extends Speech> = (text: string, rate: number, signal: AbortSignal) => Promise<S>;

/** One speech playing in the audio output. */
export interface Playing {
  stop(): void;
}

/** The audio output: its own clock in seconds, and speech started at a time on it. */
export interface AudioOut<S extends Speech> {
  now(): number;
  play(speech: S, at: number, ended: () => void): Playing;
}

/** How fast a cue may be spoken to fit its window. */
export const maxFitRate = 1.15;
/** Seconds before its start a cue's speech is scheduled. */
const scheduleAhead = 0.1;
/** Cues synthesised ahead of the next one to speak. */
const prepareAhead = 2;
/** A clock step longer than this is a seek, not playback. */
const maxStep = 0.3;
/** On play, a cue that started this recently is still spoken. */
const startSlack = 0.05;

/** What subtitles and controls show. */
export interface NarratorState {
  /** The cue to show as a subtitle: the one speaking, else the one the playhead is in. */
  active: number | null;
  /** Whether a voice is speaking. */
  speaking: boolean;
  /** Whether the scene is held for the voice (still synthesising, or running past its cue). */
  waiting: boolean;
}

interface Prepared<S> {
  speech: Promise<S>;
  done: S | null;
  failed: boolean;
  abort: AbortController;
}

/** The rate a cue is spoken at: `speed`, sped up to `maxFitRate` times when it would run past its window. */
export function fitRate(duration: number, window: number, speed: number): number {
  if (window <= 0 || duration <= window) return speed;
  return speed * Math.min(maxFitRate, duration / window);
}

/** The cue the playhead at `time` is in, or null. */
export function cueAt(cues: NarrationCue[], time: number): number | null {
  const index = cues.findIndex((cue) => cue.start <= time && time < cue.end);
  return index < 0 ? null : index;
}

/** The first cue starting at or after `time`. */
const nextCue = (cues: NarrationCue[], time: number) => {
  const index = cues.findIndex((cue) => cue.start >= time);
  return index < 0 ? cues.length : index;
};

/**
 * Narrates `cues` on `clock`. Seeking or pausing stops the voice; cues whose
 * start the playhead skipped are not spoken (no backlog), the subtitle still
 * shows them.
 */
export class Narrator<S extends Speech> {
  private cues: NarrationCue[] = [];
  private speed = 1;
  private voiced = false;
  private prepared = new Map<number, Prepared<S>>();
  /** The next cue to speak. */
  private cursor = 0;
  private current: { index: number; playing: Playing } | null = null;
  private lastTime: number | null = null;
  private wasPlaying = false;
  private holdAt: number | null = null;
  private state: NarratorState = { active: null, speaking: false, waiting: false };
  private readonly listeners = new Set<() => void>();
  private readonly unsubscribe: () => void;

  constructor(
    private readonly clock: NarrationClock,
    private readonly out: AudioOut<S>,
    private readonly synthesize: Synthesize<S>,
  ) {
    this.unsubscribe = clock.subscribe(() => this.update());
  }

  getState = () => this.state;

  subscribe = (listener: () => void) => {
    this.listeners.add(listener);
    return () => {
      this.listeners.delete(listener);
    };
  };

  /** Replaces the cues; speech in progress stops. */
  setCues(cues: NarrationCue[]) {
    this.cues = cues;
    this.reset();
  }

  /** Whether cues are spoken (false: subtitles only) and how fast; changes drop prepared speech. */
  setVoice(voiced: boolean, speed: number) {
    if (voiced === this.voiced && speed === this.speed) return;
    this.voiced = voiced;
    this.speed = speed;
    this.reset();
  }

  /** Stops speaking and lets go of the clock. */
  dispose() {
    this.unsubscribe();
    this.stopSpeech();
    this.dropPrepared(() => true);
    this.setHold(null);
  }

  private reset() {
    this.stopSpeech();
    this.dropPrepared(() => true);
    this.lastTime = null;
    this.update();
  }

  private stopSpeech() {
    this.current?.playing.stop();
    this.current = null;
  }

  private dropPrepared(drop: (index: number) => boolean) {
    for (const [index, prepared] of this.prepared) {
      if (!drop(index)) continue;
      prepared.abort.abort();
      this.prepared.delete(index);
    }
  }

  private setHold(at: number | null) {
    if (at === this.holdAt) return;
    this.holdAt = at;
    this.clock.hold(at);
  }

  /** Synthesises cue `index` at its fitted rate, once. */
  private prepare(index: number): Prepared<S> {
    let prepared = this.prepared.get(index);
    if (prepared) return prepared;
    const cue = this.cues[index];
    const abort = new AbortController();
    const speed = this.speed;
    const speech = (async () => {
      const first = await this.synthesize(cue.text, speed, abort.signal);
      const rate = fitRate(first.duration, cue.end - cue.start, speed);
      return rate === speed ? first : this.synthesize(cue.text, rate, abort.signal);
    })();
    prepared = { speech, done: null, failed: false, abort };
    const entry = prepared;
    speech.then(
      (done) => {
        entry.done = done;
        if (this.prepared.get(index) === entry) this.update();
      },
      () => {
        entry.failed = true;
        if (this.prepared.get(index) === entry) this.update();
      },
    );
    this.prepared.set(index, prepared);
    return prepared;
  }

  private update() {
    const { time, playing } = this.clock.getState();
    const jumped = this.lastTime !== null && (time < this.lastTime - 1e-6 || time - this.lastTime > maxStep);
    const started = playing && !this.wasPlaying;
    if (!playing || jumped) this.stopSpeech();
    if (started || jumped || this.lastTime === null) this.cursor = nextCue(this.cues, time - (started ? startSlack : 0));
    this.lastTime = time;
    this.wasPlaying = playing;

    let hold: number | null = null;
    if (playing && this.voiced) hold = this.speak(time);
    this.setHold(hold);
    if (this.voiced && (playing || this.prepared.size > 0)) {
      const keep = (index: number) => index >= this.cursor && index <= this.cursor + prepareAhead;
      this.dropPrepared((index) => !keep(index) && index !== this.current?.index);
      if (playing) for (let i = this.cursor; i < Math.min(this.cues.length, this.cursor + prepareAhead + 1); i++) this.prepare(i);
    }

    const speaking = this.current !== null;
    const active = this.current?.index ?? cueAt(this.cues, time);
    this.setState({ active, speaking, waiting: hold !== null && time >= hold - 1e-6 });
  }

  /** Starts the cue that is due, and returns where the clock must stop, if anywhere. */
  private speak(time: number): number | null {
    if (this.current) return this.cues[this.current.index].end;
    while (this.cursor < this.cues.length) {
      const index = this.cursor;
      const cue = this.cues[index];
      if (cue.start - time > scheduleAhead) return null;
      const prepared = this.prepare(index);
      if (prepared.failed) {
        this.cursor++;
        continue;
      }
      if (!prepared.done) return cue.start;
      const at = this.out.now() + Math.max(0, cue.start - time);
      const playing = this.out.play(prepared.done, at, () => {
        if (this.current?.playing !== playing) return;
        this.current = null;
        this.prepared.delete(index);
        this.update();
      });
      this.current = { index, playing };
      this.cursor++;
      return cue.end;
    }
    return null;
  }

  private setState(next: NarratorState) {
    const s = this.state;
    if (s.active === next.active && s.speaking === next.speaking && s.waiting === next.waiting) return;
    this.state = next;
    this.listeners.forEach((listener) => listener());
  }
}
