import { describe, expect, it } from 'vitest';
import { cueAt, fitRate, maxFitRate, Narrator, type AudioOut, type NarrationClock, type Speech } from './narrator';

/** The engine's clock: ticks advance `time` unless held, like `createEngine`'s `tick`. */
class FakeClock implements NarrationClock {
  time = 0;
  playing = false;
  held = false;
  holdAt: number | null = null;
  listeners = new Set<() => void>();
  getState = () => ({ time: this.time, playing: this.playing });
  subscribe = (listener: () => void) => {
    this.listeners.add(listener);
    return () => this.listeners.delete(listener);
  };
  hold(at: number | null) {
    this.holdAt = at;
    if (at === null || at > this.time) this.held = false;
  }
  emit = () => this.listeners.forEach((l) => l());
  play() {
    this.playing = true;
    this.emit();
  }
  pause() {
    this.playing = false;
    this.holdAt = null;
    this.held = false;
    this.emit();
  }
  seek(time: number) {
    this.time = time;
    this.holdAt = null;
    this.held = false;
    this.emit();
  }
  tick(dt: number) {
    if (!this.playing) return;
    if (this.holdAt !== null && this.time + dt >= this.holdAt) {
      this.time = Math.max(this.time, this.holdAt);
      this.held = true;
    } else this.time += dt;
    this.emit();
  }
}

interface FakeSpeech extends Speech {
  text: string;
  rate: number;
}

/** Audio output on a clock of its own that tests advance with the engine's. */
class FakeOut implements AudioOut<FakeSpeech> {
  clock = 0;
  plays: { speech: FakeSpeech; at: number; ended: () => void; stopped: boolean }[] = [];
  now = () => this.clock;
  play(speech: FakeSpeech, at: number, ended: () => void) {
    const entry = { speech, at, ended, stopped: false };
    this.plays.push(entry);
    return { stop: () => (entry.stopped = true) };
  }
}

/** Speech lasting `seconds(text)` at rate 1; resolves at once unless `manual`. */
function fakeVoice(seconds: (text: string) => number, manual = false) {
  const calls: { text: string; rate: number; resolve: () => void; signal: AbortSignal }[] = [];
  const synth = (text: string, rate: number, signal: AbortSignal) =>
    new Promise<FakeSpeech>((resolve, reject) => {
      const done = () => resolve({ text, rate, duration: seconds(text) / rate });
      signal.addEventListener('abort', () => reject(new DOMException('aborted', 'AbortError')));
      calls.push({ text, rate, resolve: done, signal });
      if (!manual) done();
    });
  return { synth, calls };
}

const flush = () => new Promise((resolve) => setTimeout(resolve, 0));

/** Steps both clocks by `dt` seconds, `steps` times, letting promises settle. */
async function run(clock: FakeClock, out: FakeOut, seconds: number, dt = 0.05) {
  for (let t = 0; t < seconds - 1e-9; t += dt) {
    out.clock += dt;
    clock.tick(dt);
    await flush();
  }
}

const cues = [
  { start: 1, end: 3, text: 'one' },
  { start: 4, end: 6, text: 'two' },
  { start: 7, end: 9, text: 'three' },
];

describe('fitRate', () => {
  it('speeds speech up to fit its window, at most 1.15 times', () => {
    expect(fitRate(2, 3, 1)).toBe(1);
    expect(fitRate(3.3, 3, 1)).toBeCloseTo(1.1);
    expect(fitRate(6, 3, 1)).toBe(maxFitRate);
    expect(fitRate(3.3, 3, 1.2)).toBeCloseTo(1.32);
  });
});

describe('cueAt', () => {
  it('finds the cue the playhead is in', () => {
    expect(cueAt(cues, 0.5)).toBeNull();
    expect(cueAt(cues, 1)).toBe(0);
    expect(cueAt(cues, 3)).toBeNull();
    expect(cueAt(cues, 8.9)).toBe(2);
  });
});

describe('Narrator', () => {
  it('starts each cue at its time on the audio clock', async () => {
    const clock = new FakeClock();
    const out = new FakeOut();
    const voice = fakeVoice(() => 1.5);
    const narrator = new Narrator(clock, out, voice.synth);
    narrator.setCues(cues);
    narrator.setVoice(true, 1);
    clock.play();
    await flush();
    for (let i = 0; i < 400 && clock.time < 9; i++) {
      await run(clock, out, 0.05);
      const last = out.plays.at(-1);
      if (last && out.clock >= last.at + last.speech.duration && !last.stopped) {
        const ended = last.ended;
        last.stopped = true;
        ended();
      }
    }
    expect(out.plays.map((p) => p.speech.text)).toEqual(['one', 'two', 'three']);
    // Audio and engine clocks run together here, so each cue starts at its own time.
    out.plays.forEach((p, i) => expect(p.at).toBeCloseTo(cues[i].start, 5));
    expect(clock.held).toBe(false);
  });

  it('holds the scene at the cue end until the voice finishes', async () => {
    const clock = new FakeClock();
    const out = new FakeOut();
    const narrator = new Narrator(clock, out, fakeVoice(() => 3).synth);
    narrator.setCues([{ start: 1, end: 3, text: 'long' }]);
    narrator.setVoice(true, 1);
    clock.play();
    await run(clock, out, 1.1);
    expect(out.plays).toHaveLength(1);
    // 3 s of speech in a 2 s window: 1.15x gives 2.61 s.
    expect(out.plays[0].speech.rate).toBe(maxFitRate);
    await run(clock, out, 2.5);
    expect(clock.time).toBe(3);
    expect(clock.held).toBe(true);
    expect(narrator.getState()).toMatchObject({ active: 0, speaking: true, waiting: true });
    out.plays[0].ended();
    expect(clock.holdAt).toBeNull();
    await run(clock, out, 0.2);
    expect(clock.time).toBeGreaterThan(3);
    expect(narrator.getState()).toMatchObject({ active: null, speaking: false });
  });

  it('waits at the cue start until its speech is ready', async () => {
    const clock = new FakeClock();
    const out = new FakeOut();
    const voice = fakeVoice(() => 1, true);
    const narrator = new Narrator(clock, out, voice.synth);
    narrator.setCues([cues[0]]);
    narrator.setVoice(true, 1);
    clock.play();
    await run(clock, out, 2);
    expect(clock.time).toBe(1);
    expect(clock.held).toBe(true);
    expect(narrator.getState().waiting).toBe(true);
    expect(narrator.getState().active).toBe(0);
    voice.calls[0].resolve();
    await flush();
    expect(out.plays).toHaveLength(1);
    expect(out.plays[0].at).toBeCloseTo(out.clock);
    expect(clock.held).toBe(false);
    expect(clock.holdAt).toBe(3);
  });

  it('stops speaking on seek and pause, without a backlog', async () => {
    const clock = new FakeClock();
    const out = new FakeOut();
    const voice = fakeVoice(() => 1.5);
    const narrator = new Narrator(clock, out, voice.synth);
    narrator.setCues(cues);
    narrator.setVoice(true, 1);
    clock.play();
    await run(clock, out, 1.5);
    expect(out.plays).toHaveLength(1);
    clock.seek(4.5);
    expect(out.plays[0].stopped).toBe(true);
    await run(clock, out, 1);
    // Cue two's start was skipped: it shows but is not spoken.
    expect(out.plays).toHaveLength(1);
    expect(narrator.getState().active).toBe(1);
    await run(clock, out, 2);
    expect(out.plays.map((p) => p.speech.text)).toEqual(['one', 'three']);
    clock.pause();
    expect(out.plays[1].stopped).toBe(true);
    expect(clock.holdAt).toBeNull();
  });

  it('cancels speech prepared for cues a seek skipped', async () => {
    const clock = new FakeClock();
    const out = new FakeOut();
    const voice = fakeVoice(() => 1, true);
    const narrator = new Narrator(clock, out, voice.synth);
    const many = Array.from({ length: 10 }, (_, i) => ({ start: i * 3 + 1, end: i * 3 + 3, text: `cue ${i}` }));
    narrator.setCues(many);
    narrator.setVoice(true, 1);
    clock.play();
    expect(voice.calls.map((c) => c.text)).toEqual(['cue 0', 'cue 1', 'cue 2']);
    clock.seek(20);
    expect(voice.calls.slice(0, 3).every((c) => c.signal.aborted)).toBe(true);
    expect(voice.calls.slice(3).map((c) => c.text)).toEqual(['cue 7', 'cue 8', 'cue 9']);
  });

  it('only shows subtitles when muted', async () => {
    const clock = new FakeClock();
    const out = new FakeOut();
    const voice = fakeVoice(() => 1);
    const narrator = new Narrator(clock, out, voice.synth);
    narrator.setCues(cues);
    narrator.setVoice(false, 1);
    clock.play();
    await run(clock, out, 5);
    expect(voice.calls).toHaveLength(0);
    expect(out.plays).toHaveLength(0);
    expect(clock.holdAt).toBeNull();
    expect(narrator.getState().active).toBe(1);
  });

  it('skips a cue the voice failed on', async () => {
    const clock = new FakeClock();
    const out = new FakeOut();
    const narrator = new Narrator(clock, out, () => Promise.reject(new Error('offline')));
    narrator.setCues(cues);
    narrator.setVoice(true, 1);
    clock.play();
    await run(clock, out, 5);
    expect(clock.time).toBeCloseTo(5);
    expect(out.plays).toHaveLength(0);
  });
});
