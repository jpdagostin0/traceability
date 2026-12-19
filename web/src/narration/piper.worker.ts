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
async function loadRuntime(): Promise<Ort> {
  const jspi = typeof (WebAssembly as unknown as { Suspending?: unknown }).Suspending === 'function';
  const gpu = 'gpu' in navigator && (await (navigator as Navigator & { gpu: GPU }).gpu.requestAdapter()) !== null;
  if (jspi && gpu) {
    backend = 'webgpu';
    return (await import('onnxruntime-web/jspi')) as unknown as Ort;
  }
  backend = 'wasm';
  return (await import('onnxruntime-web/wasm')) as unknown as Ort;
}

async function init() {
  ort = await loadRuntime();
  ort.env.wasm.numThreads = 1;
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
  post({ type: 'ready', backend, speakers: config.num_speakers, sampleRate: config.audio.sample_rate });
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

/** Phoneme ids for one utterance, the way Piper's own frontend builds them. */
async function phonemeIds(text: string): Promise<number[]> {
  const { phonemize } = await import('phonemizer');
  const map = config!.phoneme_id_map;
  const sentences = await phonemize(text, config!.espeak?.voice ?? 'en-us');
  const ids: number[] = [];
  for (const sentence of sentences) {
    ids.push(...map['^'], ...map['_']);
    for (const phoneme of Array.from(sentence.trim().normalize('NFD'))) {
      if (phoneme in map) ids.push(...map[phoneme], ...map['_']);
    }
    ids.push(...map['$']);
  }
  return ids;
}

async function speak(id: number, text: string, voice: VoiceChoice, rate: number) {
  const ids = await phonemeIds(text);
  const O = ort!;
  const scales = config!.inference;
  const inputs: Record<string, Tensor> = {
    input: new O.Tensor('int64', BigInt64Array.from(ids, BigInt), [1, ids.length]),
    input_lengths: new O.Tensor('int64', BigInt64Array.from([BigInt(ids.length)]), [1]),
    scales: new O.Tensor('float32', Float32Array.from([scales.noise_scale, scales.length_scale / rate, scales.noise_w]), [3]),
  };
  if (config!.num_speakers > 1) inputs.sid = new O.Tensor('int64', BigInt64Array.from([BigInt(voice.speaker)]), [1]);
  const started = performance.now();
  const results = await session!.run(inputs);
  const sampleRate = config!.audio.sample_rate;
  let audio: Float32Array = new Float32Array(results.output.data as Float32Array);
  const synthesised = performance.now();
  if (voice.pitch) audio = await reshape(audio, sampleRate, voice.pitch);
  const ms = synthesised - started;
  post({ type: 'audio', id, audio, sampleRate, ms, pitchMs: performance.now() - synthesised }, [audio.buffer]);
}

self.addEventListener('message', (event: MessageEvent<WorkerRequest>) => {
  const request = event.data;
  const run = request.type === 'init' ? init() : speak(request.id, request.text, request.voice, request.rate);
  run.catch((error: unknown) => post({ type: 'error', id: request.type === 'speak' ? request.id : null, message: String(error) }));
});
