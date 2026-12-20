// Development check: load the voice, speak a sentence, report timings.
import type { WorkerReply } from './protocol';

export async function spike(text: string, speaker = 0) {
  const worker = new Worker(new URL('./piper.worker.ts', import.meta.url), { type: 'module' });
  const replies: WorkerReply[] = [];
  const next = (type: WorkerReply['type']) =>
    new Promise<WorkerReply>((resolve, reject) => {
      const listener = (event: MessageEvent<WorkerReply>) => {
        if (event.data.type === 'progress') return;
        replies.push(event.data);
        if (event.data.type === type || event.data.type === 'error') {
          worker.removeEventListener('message', listener);
          if (event.data.type === 'error') reject(new Error(event.data.message));
          else resolve(event.data);
        }
      };
      worker.addEventListener('message', listener);
    });
  const t0 = performance.now();
  worker.postMessage({ type: 'init' });
  const ready = await next('ready');
  const t1 = performance.now();
  const runs = [];
  for (let i = 0; i < 3; i++) {
    worker.postMessage({ type: 'speak', id: i, segments: [text], voice: { speaker, pitch: null }, rate: 1 });
    const audio = (await next('audio')) as Extract<WorkerReply, { type: 'audio' }>;
    runs.push({ ms: Math.round(audio.ms), seconds: audio.audio.length / audio.sampleRate, peak: Math.max(...audio.audio.slice(0, 50000).map(Math.abs)) });
  }
  worker.terminate();
  return { ready, loadMs: Math.round(t1 - t0), runs };
}
