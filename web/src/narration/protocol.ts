// Messages between the page and the Piper worker.
import type { PitchShape } from './pitch';

/** The part of a Piper voice's `.onnx.json` the worker reads. */
export interface VoiceConfig {
  audio: { sample_rate: number };
  espeak?: { voice: string };
  inference: { noise_scale: number; length_scale: number; noise_w: number };
  num_speakers: number;
  phoneme_id_map: Record<string, number[]>;
}

/** Who speaks: a libritts_r speaker, with its pitch reshaped when `pitch` is set. */
export interface VoiceChoice {
  speaker: number;
  pitch: PitchShape | null;
}

export type WorkerRequest = { type: 'init' } | { type: 'speak'; id: number; text: string; voice: VoiceChoice; rate: number };

export type WorkerReply =
  | { type: 'progress'; loaded: number; total: number }
  | { type: 'ready'; backend: 'webgpu' | 'wasm'; speakers: number; sampleRate: number }
  /** `ms` is the synthesis time, `pitchMs` the pitch reshaping's (0 when off). */
  | { type: 'audio'; id: number; audio: Float32Array; sampleRate: number; ms: number; pitchMs: number }
  | { type: 'error'; id: number | null; message: string };
