// The page's side of the Piper worker: one shared worker, started on the
// first request, that speaks one utterance at a time.
import { gpuPowerPreference } from '../engine/gpu';
import type { VoiceChoice, WorkerReply, WorkerRequest } from './protocol';

/** Where the voice is: not started, downloading or loading the model, ready, or failed. */
export type VoiceStatus =
  | { state: 'off' }
  | { state: 'loading'; loaded: number; total: number }
  | { state: 'ready'; backend: 'webgpu' | 'wasm'; gpu?: string }
  | { state: 'failed'; message: string };

/** A synthesised utterance: mono samples at `sampleRate`. */
export interface VoiceAudio {
  samples: Float32Array;
  sampleRate: number;
  /** Seconds of audio. */
  duration: number;
  /** Seconds into the audio where each requested segment's words begin (the first is about 0). */
  marks: number[];
  /** Milliseconds spent synthesising and reshaping the pitch, for measurements. */
  ms?: { synthesis: number; pitch: number };
}

interface Job {
  id: number;
  segments: string[];
  voice: VoiceChoice;
  rate: number;
  resolve: (audio: VoiceAudio) => void;
  reject: (error: unknown) => void;
  signal: AbortSignal;
}

const aborted = () => new DOMException('The speech was cancelled.', 'AbortError');

/** The Piper voice behind a lazily started worker; requests run one at a time, in order. */
export class Voice {
  private worker: Worker | null = null;
  private status: VoiceStatus = { state: 'off' };
  private readonly listeners = new Set<() => void>();
  private queue: Job[] = [];
  private running: Job | null = null;
  private nextId = 1;

  constructor(private readonly spawn: () => Worker) {}

  getStatus = () => this.status;

  subscribe = (listener: () => void) => {
    this.listeners.add(listener);
    return () => {
      this.listeners.delete(listener);
    };
  };

  private setStatus(status: VoiceStatus) {
    this.status = status;
    this.listeners.forEach((listener) => listener());
  }

  /** Starts the worker and loads the model (a 78 MB download the first time, then cached). */
  start() {
    if (this.worker) return;
    this.worker = this.spawn();
    this.worker.addEventListener('message', (event: MessageEvent<WorkerReply>) => this.onReply(event.data));
    this.worker.addEventListener('error', (event) => this.fail(event.message || 'The voice worker failed to start.'));
    this.setStatus({ state: 'loading', loaded: 0, total: 0 });
    this.post({ type: 'init', powerPreference: gpuPowerPreference() });
  }

  /** Speaks `segments` (one utterance, e.g. the cues of one sentence) in `voice`; `rate` > 1 is faster. */
  speak(segments: string[], voice: VoiceChoice, rate: number, signal: AbortSignal): Promise<VoiceAudio> {
    if (signal.aborted) return Promise.reject(aborted());
    if (this.status.state === 'failed') return Promise.reject(new Error(this.status.message));
    this.start();
    return new Promise((resolve, reject) => {
      const job: Job = { id: this.nextId++, segments, voice, rate, resolve, reject, signal };
      signal.addEventListener('abort', () => {
        const index = this.queue.indexOf(job);
        if (index >= 0) this.queue.splice(index, 1);
        reject(aborted());
      });
      this.queue.push(job);
      this.pump();
    });
  }

  private post(request: WorkerRequest) {
    this.worker!.postMessage(request);
  }

  private pump() {
    if (this.running || this.status.state !== 'ready') return;
    const job = this.queue.shift();
    if (!job) return;
    this.running = job;
    this.post({ type: 'speak', id: job.id, segments: job.segments, voice: job.voice, rate: job.rate });
  }

  private fail(message: string) {
    this.setStatus({ state: 'failed', message });
    const jobs = [...(this.running ? [this.running] : []), ...this.queue];
    this.running = null;
    this.queue = [];
    jobs.forEach((job) => job.reject(new Error(message)));
  }

  private onReply(reply: WorkerReply) {
    if (reply.type === 'progress') {
      if (this.status.state === 'loading') this.setStatus({ state: 'loading', loaded: reply.loaded, total: reply.total });
    } else if (reply.type === 'ready') {
      this.setStatus({ state: 'ready', backend: reply.backend, gpu: reply.gpu });
    } else if (reply.type === 'error' && reply.id === null) {
      this.fail(reply.message);
      return;
    } else {
      const job = this.running;
      if (!job || job.id !== reply.id) return;
      this.running = null;
      if (reply.type === 'audio') {
        job.resolve({
          samples: reply.audio,
          sampleRate: reply.sampleRate,
          duration: reply.audio.length / reply.sampleRate,
          marks: reply.marks,
          ms: { synthesis: reply.ms, pitch: reply.pitchMs },
        });
      } else job.reject(new Error(reply.message));
    }
    this.pump();
  }
}

let shared: Voice | null = null;

/** The page's one voice; its worker starts on the first `speak` or `start`. */
export function sharedVoice(): Voice {
  shared ??= new Voice(() => new Worker(new URL('./piper.worker.ts', import.meta.url), { type: 'module' }));
  return shared;
}
