// Messages between the page and the Piper worker.

/** The part of a Piper voice's `.onnx.json` the worker reads. */
export interface VoiceConfig {
  audio: { sample_rate: number };
  espeak?: { voice: string };
  inference: { noise_scale: number; length_scale: number; noise_w: number };
  num_speakers: number;
  phoneme_id_map: Record<string, number[]>;
}

export type WorkerRequest = { type: 'init' } | { type: 'speak'; id: number; text: string; speaker: number; rate: number };

export type WorkerReply =
  | { type: 'progress'; loaded: number; total: number }
  | { type: 'ready'; backend: 'webgpu' | 'wasm'; speakers: number; sampleRate: number }
  | { type: 'audio'; id: number; audio: Float32Array; sampleRate: number; ms: number }
  | { type: 'error'; id: number | null; message: string };
