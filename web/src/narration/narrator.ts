// Speaks a scene's narration in step with the engine's clock: synthesises
// utterances (cues grouped into whole sentences, `utterance.ts`) ahead of the
// playhead at the listener's steady speed, starts each one at its first
// cue's time, moves the subtitle along its cues as the voice reaches them,
// and holds the scene while the voice runs past a cue. Pure logic over
// injected clock, voice and audio output, so tests drive it with fakes.
import { utterances, type Utterance } from './utterance';
import type { NarrationCue } from './vtt';

/** The part of the engine the narrator follows and holds. */
export interface NarrationClock {
  getState(): { time: number; playing: boolean };
  subscribe(listener: () => void): () => void;
  hold(at: number | null): void;
}

/** An utterance's speech, ready to play: `duration` in seconds of audio. */
export interface Speech {
  duration: number;
  /** Seconds into the speech where each of its cues' words begin, one per cue. */
  marks: number[];
}

/** Speaks the texts of one utterance's cues as one utterance; `rate` > 1 speaks faster. Rejects with an AbortError when `signal` aborts. */
export type Synthesize<S extends Speech> = (texts: string[], rate: number, signal: AbortSignal) => Promise<S>;

/** One speech playing in the audio output. */
export interface Playing {
  stop(): void;
}

/** The audio output: its own clock in seconds, and speech started at a time on it. */
export interface AudioOut<S extends Speech> {
  now(): number;
  play(speech: S, at: number, ended: () => void): Playing;
  /** Calls `callback` once the clock reaches `at` (the engine's clock is still while held); returns a cancel. */
  wake(at: number, callback: () => void): () => void;
}

/**
 * Least silence between two utterances at speed 1, in seconds: when a voice
 * ran past its cue and the next cue starts right away, the next waits this
 * long, as a speaker pauses between sentences.
 */
export const utterancePause = 0.25;
/** Seconds before its start an utterance's speech is scheduled. */
const scheduleAhead = 0.1;
/** Utterances synthesised ahead of the next one to speak. */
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

/** The cue the playhead at `time` is in, or null. */
export function cueAt(cues: NarrationCue[], time: number): number | null {
  const index = cues.findIndex((cue) => cue.start <= time && time < cue.end);
  return index < 0 ? null : index;
}

/** The part of a speech `elapsed` seconds in: the index of the last mark reached. */
export function partAt(marks: number[], elapsed: number): number {
  let part = 0;
  while (part + 1 < marks.length && marks[part + 1] <= elapsed) part++;
  return part;
}

/**
 * Narrates `cues` on `clock`. Seeking or pausing stops the voice; utterances
 * whose first cue the playhead skipped are not spoken (no backlog), the
 * subtitle still shows their cues.
 */
export class Narrator<S extends Speech> {
  private cues: NarrationCue[] = [];
  private groups: Utterance[] = [];
  private speed = 1;
  private voiced = false;
  /** Speech by utterance index. */
  private prepared = new Map<number, Prepared<S>>();
  /** The next utterance to speak. */
  private cursor = 0;
  private current: { index: number; playing: Playing; at: number; speech: S } | null = null;
  /** Audio time the last utterance ended, for the pause before the next. */
  private lastEnd = -Infinity;
  private alarm: { at: number; cancel: () => void } | null = null;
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
    this.groups = utterances(cues);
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
    this.lastEnd = -Infinity;
    this.setAlarm(null);
  }

  private setAlarm(at: number | null) {
    if (this.alarm?.at === at) return;
    this.alarm?.cancel();
    this.alarm = at === null ? null : { at, cancel: this.out.wake(at, () => ((this.alarm = null), this.update())) };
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

  /** Synthesises utterance `index` at the listener's speed, once. */
  private prepare(index: number): Prepared<S> {
    let prepared = this.prepared.get(index);
    if (prepared) return prepared;
    const { first, last } = this.groups[index];
    const abort = new AbortController();
    const texts = this.cues.slice(first, last + 1).map((cue) => cue.text);
    const speech = this.synthesize(texts, this.speed, abort.signal);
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

  /** The first utterance whose first cue starts at or after `time`. */
  private nextUtterance(time: number) {
    const index = this.groups.findIndex((group) => this.cues[group.first].start >= time);
    return index < 0 ? this.groups.length : index;
  }

  private update() {
    const { time, playing } = this.clock.getState();
    const jumped = this.lastTime !== null && (time < this.lastTime - 1e-6 || time - this.lastTime > maxStep);
    const started = playing && !this.wasPlaying;
    if (!playing || jumped) this.stopSpeech();
    if (started || jumped || this.lastTime === null) this.cursor = this.nextUtterance(time - (started ? startSlack : 0));
    this.lastTime = time;
    this.wasPlaying = playing;

    let hold: number | null = null;
    if (playing && this.voiced) hold = this.speak(time);
    this.setHold(hold);
    if (this.voiced && (playing || this.prepared.size > 0)) {
      const keep = (index: number) => index >= this.cursor && index <= this.cursor + prepareAhead;
      this.dropPrepared((index) => !keep(index) && index !== this.current?.index);
      if (playing) for (let i = this.cursor; i < Math.min(this.groups.length, this.cursor + prepareAhead + 1); i++) this.prepare(i);
    }

    const speaking = this.current !== null;
    const active = this.current ? this.spokenCue(this.current) : cueAt(this.cues, time);
    this.setState({ active, speaking, waiting: hold !== null && time >= hold - 1e-6 });
  }

  /** The cue the voice is saying now, and wakes the narrator when it reaches the next one. */
  private spokenCue(current: NonNullable<typeof this.current>): number {
    const { marks } = current.speech;
    const part = partAt(marks, this.out.now() - current.at);
    const next = marks[part + 1];
    this.setAlarm(next === undefined ? null : current.at + next);
    return this.groups[current.index].first + part;
  }

  /**
   * Starts the utterance that is due, and returns where the clock must
   * stop, if anywhere: the end of the cue the voice is saying.
   */
  private speak(time: number): number | null {
    if (this.current) return this.cues[this.spokenCue(this.current)].end;
    while (this.cursor < this.groups.length) {
      const index = this.cursor;
      const cue = this.cues[this.groups[index].first];
      if (cue.start - time > scheduleAhead) return null;
      const prepared = this.prepare(index);
      if (prepared.failed) {
        this.cursor++;
        continue;
      }
      if (!prepared.done) return cue.start;
      const speech = prepared.done;
      const at = Math.max(this.out.now() + Math.max(0, cue.start - time), this.lastEnd + utterancePause / this.speed);
      const playing = this.out.play(speech, at, () => {
        if (this.current?.playing !== playing) return;
        this.current = null;
        this.lastEnd = at + speech.duration;
        this.setAlarm(null);
        this.prepared.delete(index);
        this.update();
      });
      this.current = { index, playing, at, speech };
      this.cursor++;
      return this.cues[this.spokenCue(this.current)].end;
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
