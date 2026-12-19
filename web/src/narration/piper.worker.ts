// Piper text to speech in a worker: espeak-ng phonemes (phonemizer) into a
// Piper VITS voice run by ONNX Runtime Web, on WebGPU where the browser has
// it, else on WebAssembly. Adapted from clowerweb/piper-tts-web-demo
// (Apache-2.0); the voices are rhasspy/piper-voices (libritts_r: CC BY 4.0).
import type { InferenceSession, Tensor } from 'onnxruntime-web';
import type { VoiceConfig, WorkerReply, WorkerRequest } from './protocol';

type Ort = typeof import('onnxruntime-web');

const VOICE_BASE = 'https://huggingface.co/rhasspy/piper-voices/resolve/main/en/en_US/libritts_r/medium/';
const MODEL = 'en_US-libritts_r-medium.onnx';
const CACHE = 'traceability-piper-v1';

let ort: Ort | null = null;
let session: InferenceSession | null = null;
let config: VoiceConfig | null = null;
let backend: 'webgpu' | 'wasm' = 'wasm';

const post = (reply: WorkerReply, transfer: Transferable[] = []) => (self as unknown as Worker).postMessage(reply, transfer);

/** A response from the Cache API, fetched and stored on a miss. */
async function cached(url: string, progress?: (loaded: number, total: number) => void): Promise<Response> {
  const cache = await caches.open(CACHE);
  const hit = await cache.match(url);
  if (hit) return hit;
  const response = await fetch(url);
  if (!response.ok || !response.body) throw new Error(`${url}: HTTP ${response.status}`);
  const total = Number(response.headers.get('content-length')) || 0;
  const reader = response.body.getReader();
  const parts: Uint8Array[] = [];
  let loaded = 0;
  for (;;) {
    const { done, value } = await reader.read();
    if (done) break;
    parts.push(value);
    loaded += value.length;
    progress?.(loaded, total);
  }
  const blob = new Blob(parts as BlobPart[], { type: response.headers.get('content-type') ?? 'application/octet-stream' });
  await cache.put(url, new Response(blob));
  return new Response(blob);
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
  const [modelResponse, configResponse] = await Promise.all([
    cached(VOICE_BASE + MODEL, (loaded, total) => post({ type: 'progress', loaded, total })),
    cached(VOICE_BASE + MODEL + '.json'),
  ]);
  config = (await configResponse.json()) as VoiceConfig;
  const model = new Uint8Array(await modelResponse.arrayBuffer());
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

async function speak(id: number, text: string, speaker: number, rate: number) {
  const ids = await phonemeIds(text);
  const O = ort!;
  const scales = config!.inference;
  const inputs: Record<string, Tensor> = {
    input: new O.Tensor('int64', BigInt64Array.from(ids, BigInt), [1, ids.length]),
    input_lengths: new O.Tensor('int64', BigInt64Array.from([BigInt(ids.length)]), [1]),
    scales: new O.Tensor('float32', Float32Array.from([scales.noise_scale, scales.length_scale / rate, scales.noise_w]), [3]),
  };
  if (config!.num_speakers > 1) inputs.sid = new O.Tensor('int64', BigInt64Array.from([BigInt(speaker)]), [1]);
  const started = performance.now();
  const results = await session!.run(inputs);
  const audio = new Float32Array(results.output.data as Float32Array);
  post({ type: 'audio', id, audio, sampleRate: config!.audio.sample_rate, ms: performance.now() - started }, [audio.buffer]);
}

self.addEventListener('message', (event: MessageEvent<WorkerRequest>) => {
  const request = event.data;
  const run = request.type === 'init' ? init() : speak(request.id, request.text, request.speaker, request.rate);
  run.catch((error: unknown) => post({ type: 'error', id: request.type === 'speak' ? request.id : null, message: String(error) }));
});
