// Piper text to speech in a worker: espeak-ng phonemes (phonemizer) into a
// Piper VITS voice run by ONNX Runtime Web, on WebGPU where the browser has
// it, else on WebAssembly. Adapted from clowerweb/piper-tts-web-demo
// (Apache-2.0); the voices are rhasspy/piper-voices (libritts_r: CC BY 4.0).
// The Grant-like pitch (`pitch.ts`) is applied here, after synthesis, by the
// WORLD vocoder in web/src/wasm/voice (crates/voice).
import type { InferenceSession, Tensor } from 'onnxruntime-web';
import { wasi } from '../engine/wasi';
import type { PitchShape } from './pitch';
import type { VoiceChoice, VoiceConfig, WorkerReply, WorkerRequest } from './protocol';
import { clauses, sentences, sentenceSilence } from './utterance';

type Ort = typeof import('onnxruntime-web');

/** The voice, served by the site itself (`scripts/voice.mjs` puts it in public/voices/). */
const VOICE = new URL(`${import.meta.env.BASE_URL}voices/en_US-libritts_r-medium/`, self.location.origin).href;
const CACHE = 'traceability-piper-v2';

/** The model in parts, each under the static asset size limit. */
interface Manifest {
  sha256: string;
  size: number;
  parts: string[];
}

let ort: Ort | null = null;
let session: InferenceSession | null = null;
let config: VoiceConfig | null = null;
let backend: 'webgpu' | 'wasm' = 'wasm';
/** The adapter the WebGPU session runs on. */
let adapter: GPUAdapter | null = null;

const post = (reply: WorkerReply, transfer: Transferable[] = []) => (self as unknown as Worker).postMessage(reply, transfer);

async function fetchOk(url: string): Promise<Response> {
  const response = await fetch(url);
  if (!response.ok || !response.body) throw new Error(`${url}: HTTP ${response.status}`);
  return response;
}

/** The model's bytes from the Cache API, or downloaded part by part and stored there. */
async function loadModel(): Promise<Uint8Array> {
  const manifest = (await (await fetchOk(VOICE + 'manifest.json')).json()) as Manifest;
  const cache = await caches.open(CACHE);
  const key = `${VOICE}model.onnx?sha256=${manifest.sha256}`;
  const hit = await cache.match(key);
  if (hit) return new Uint8Array(await hit.arrayBuffer());
  const model = new Uint8Array(manifest.size);
  let loaded = 0;
  for (const part of manifest.parts) {
    const reader = (await fetchOk(VOICE + part)).body!.getReader();
    for (;;) {
      const { done, value } = await reader.read();
      if (done) break;
      model.set(value, loaded);
      loaded += value.length;
      post({ type: 'progress', loaded, total: manifest.size });
    }
  }
  if (loaded !== manifest.size) throw new Error(`voice model: ${loaded} of ${manifest.size} bytes`);
  await cache.put(key, new Response(model));
  for (const old of (await caches.keys()).filter((name) => name.startsWith('traceability-piper-') && name !== CACHE)) await caches.delete(old);
  return model;
}

/** The WebGPU-capable runtime where the browser has JSPI, else the plain WebAssembly one. */
async function loadRuntime(powerPreference: GPUPowerPreference | undefined): Promise<Ort> {
  const jspi = typeof (WebAssembly as unknown as { Suspending?: unknown }).Suspending === 'function';
  if ('gpu' in navigator) {
    adapter = await (navigator as Navigator & { gpu: GPU }).gpu.requestAdapter({ powerPreference }).catch(() => null);
  }
  if (jspi && adapter) {
    backend = 'webgpu';
    return (await import('onnxruntime-web/jspi')) as unknown as Ort;
  }
  backend = 'wasm';
  return (await import('onnxruntime-web/wasm')) as unknown as Ort;
}

async function init(powerPreference?: GPUPowerPreference) {
  ort = await loadRuntime(powerPreference);
  ort.env.wasm.numThreads = 1;
  // Without it ONNX Runtime asks for an adapter of its own, the browser's default.
  if (backend === 'webgpu' && adapter) ort.env.webgpu.adapter = adapter;
  const [model, configResponse] = await Promise.all([loadModel(), fetchOk(VOICE + 'config.json')]);
  config = (await configResponse.json()) as VoiceConfig;
  try {
    session = await ort.InferenceSession.create(model, { executionProviders: [backend] });
  } catch (error) {
    if (backend !== 'webgpu') throw error;
    console.warn('piper: WebGPU session failed, using WebAssembly', error);
    backend = 'wasm';
    session = await ort.InferenceSession.create(model, { executionProviders: ['wasm'] });
  }
  const gpu = backend === 'webgpu' ? adapter?.info.vendor : undefined;
  post({ type: 'ready', backend, gpu, speakers: config.num_speakers, sampleRate: config.audio.sample_rate });
}

type Reshape = typeof import('../wasm/voice/pipeline_voice.js').reshape_pitch;
let reshaper: Promise<Reshape> | null = null;

/** WORLD's pitch reshaping, loaded on first use (a ~130 KB module). */
function loadReshaper(): Promise<Reshape> {
  reshaper ??= import('../wasm/voice/pipeline_voice.js').then(async (module) => {
    const exports = await module.default();
    // WASI libc's stdio (never used by WORLD) reads the module's memory through the shim.
    wasi.inst = { exports } as unknown as typeof wasi.inst;
    return module.reshape_pitch;
  });
  return reshaper;
}

/**
 * `audio` with its pitch remapped by `shape`: F0, CheapTrick envelope, D4C
 * aperiodicity, resynthesis. F0 by Harvest (about 0.2 s per second of audio)
 * when Piper runs on the GPU; on the CPU, where Piper itself takes about
 * 0.4 s per second, by Dio + StoneMask (about 0.07 s) so the voice stays
 * well ahead of the scene.
 */
async function reshape(audio: Float32Array, sampleRate: number, shape: PitchShape): Promise<Float32Array> {
  const reshapePitch = await loadReshaper();
  return reshapePitch(audio, sampleRate, shape.speakerMedianHz, shape.targetMedianHz, shape.k, backend === 'wasm');
}

const phonemizer = () => import('phonemizer');

/** Espeak's phonemes for a piece of text without its clause punctuation (it drops punctuation). */
async function phonemesOf(text: string): Promise<string> {
  const { phonemize } = await phonemizer();
  const lines = await phonemize(text, config!.espeak?.voice ?? 'en-us');
  return lines.map((line) => line.trim()).join(' ');
}

/** Ids of one sentence, the way Piper builds them: BOS, each phoneme followed by the pad, EOS. */
function sentenceIds(phonemes: string[]): { ids: number[]; count: number[] } {
  const map = config!.phoneme_id_map;
  const ids = [...map['^'], ...map['_']];
  // Phonemes before each phoneme index, so segment marks can be placed by phoneme count.
  const count: number[] = [];
  let n = 0;
  for (const phoneme of phonemes) {
    count.push(n);
    if (!(phoneme in map)) continue;
    ids.push(...map[phoneme], ...map['_']);
    n++;
  }
  count.push(n);
  ids.push(...map['$']);
  return { ids, count };
}

async function infer(ids: number[], voice: VoiceChoice, rate: number): Promise<Float32Array> {
  const O = ort!;
  const scales = config!.inference;
  const inputs: Record<string, Tensor> = {
    input: new O.Tensor('int64', BigInt64Array.from(ids, BigInt), [1, ids.length]),
    input_lengths: new O.Tensor('int64', BigInt64Array.from([BigInt(ids.length)]), [1]),
    scales: new O.Tensor('float32', Float32Array.from([scales.noise_scale, scales.length_scale / rate, scales.noise_w]), [3]),
  };
  if (config!.num_speakers > 1) inputs.sid = new O.Tensor('int64', BigInt64Array.from([BigInt(voice.speaker)]), [1]);
  const results = await session!.run(inputs);
  return new Float32Array(results.output.data as Float32Array);
}

async function speak(id: number, segments: string[], voice: VoiceChoice, rate: number) {
  const pieces = await Promise.all(
    clauses(segments).map(async (piece) => ({ ...piece, phonemes: Array.from((await phonemesOf(piece.text)).normalize('NFD')) })),
  );
  const sampleRate = config!.audio.sample_rate;
  const started = performance.now();
  const chunks: Float32Array[] = [];
  const marks: number[] = new Array(segments.length).fill(-1);
  let length = 0;
  for (const sentence of sentences(pieces)) {
    if (chunks.length > 0) {
      const pause = new Float32Array(Math.round((sentenceSilence * sampleRate) / rate));
      chunks.push(pause);
      length += pause.length;
    }
    const { ids, count } = sentenceIds(sentence.phonemes);
    const audio = await infer(ids, voice, rate);
    const total = Math.max(1, count.at(-1)!);
    for (const [segment, at] of sentence.starts) {
      if (marks[segment] < 0) marks[segment] = (length + (count[at] / total) * audio.length) / sampleRate;
    }
    chunks.push(audio);
    length += audio.length;
  }
  let audio: Float32Array = new Float32Array(length);
  let offset = 0;
  for (const chunk of chunks) {
    audio.set(chunk, offset);
    offset += chunk.length;
  }
  // A segment with no words starts where the one before it does.
  marks.forEach((mark, i) => (marks[i] = mark >= 0 ? mark : i > 0 ? marks[i - 1] : 0));
  const synthesised = performance.now();
  if (voice.pitch && audio.length > 0) audio = await reshape(audio, sampleRate, voice.pitch);
  const ms = synthesised - started;
  post({ type: 'audio', id, audio, sampleRate, marks, ms, pitchMs: performance.now() - synthesised }, [audio.buffer]);
}

self.addEventListener('message', (event: MessageEvent<WorkerRequest>) => {
  const request = event.data;
  const run = request.type === 'init' ? init(request.powerPreference) : speak(request.id, request.segments, request.voice, request.rate);
  run.catch((error: unknown) => post({ type: 'error', id: request.type === 'speak' ? request.id : null, message: String(error) }));
});
