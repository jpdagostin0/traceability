import { createStore, get, set } from 'idb-keyval';
import type { CameraPose, Engine } from '../engine/types';
import { engineLease } from '../project/lease';
import { loadChapter } from './catalog';
import { chapterScene } from './scene';
import type { Chapter, ChapterContent } from './types';

/** Pixel size of a gallery thumbnail: 16:9, about twice the card's CSS width. */
export const thumbnailSize = { width: 640, height: 360 };

/** The camera when neither the metadata nor the scene's keyframes give one. */
const fallbackCamera: CameraPose = { focus: [0, 0, 0], yaw: 0.6, pitch: 0.45, radius: 6 };

const database = createStore('traceability-demos', 'thumbnails');
const urls = new Map<string, Promise<string>>();
let queue: Promise<unknown> = Promise.resolve();

/** A digest of everything that changes the picture: the scene, its files, the moment, the size and the theme. */
async function cacheKey(chapter: Chapter, content: ChapterContent, dark: boolean): Promise<string> {
  const encoder = new TextEncoder();
  const parts = [
    encoder.encode(content.lua),
    ...content.files.flatMap((file) => [encoder.encode(`\0${file.path}\0`), file.data]),
    encoder.encode(JSON.stringify([chapter.meta.thumbnail, thumbnailSize, dark])),
  ];
  const bytes = new Uint8Array(await new Blob(parts as BlobPart[]).arrayBuffer());
  const digest = new Uint8Array(await crypto.subtle.digest('SHA-256', bytes));
  return `${chapter.series}/${chapter.slug}|${Array.from(digest.slice(0, 12), (b) => b.toString(16).padStart(2, '0')).join('')}`;
}

/** Renders the still with the chapter's scene in the engine; never returns a picture of another scene. */
async function render(engine: Engine, chapter: Chapter, content: ChapterContent): Promise<Blob> {
  const { status, statusMessage } = engine.getState();
  if (status === 'unsupported' || status === 'failed') throw new Error(statusMessage ?? 'The 3D view is not available.');
  const scene = chapterScene(chapter, content);
  await engineLease.show(engine, scene);
  const { time, camera } = chapter.meta.thumbnail;
  const pose = camera ?? engine.keyframedCamera(time) ?? fallbackCamera;
  const blob = await engine.renderStill({ time, camera: pose }, thumbnailSize);
  if (engineLease.shown() !== scene.key) throw new Error('Another scene took the engine.');
  return blob;
}

async function fetchThumbnail(engine: Engine, chapter: Chapter, content: ChapterContent, key: string): Promise<string> {
  const stored = await get<Blob>(key, database).catch(() => undefined);
  if (stored) return URL.createObjectURL(stored);
  const blob = await render(engine, chapter, content);
  // Storage may be full or unavailable; the picture still shows this time.
  await set(key, blob, database).catch(() => undefined);
  return URL.createObjectURL(blob);
}

/**
 * An object URL of the chapter's gallery picture: from memory, from
 * IndexedDB, or rendered by the engine at `meta.thumbnail`. Renders run one
 * at a time; `signal` drops the ones still waiting. Rejects without WebGPU.
 */
export function thumbnail(engine: Engine, chapter: Chapter, dark: boolean, signal: AbortSignal): Promise<string> {
  const job = async () => {
    signal.throwIfAborted();
    const content = await loadChapter(chapter);
    const key = await cacheKey(chapter, content, dark);
    let url = urls.get(key);
    if (!url) {
      url = fetchThumbnail(engine, chapter, content, key);
      url.catch(() => urls.delete(key));
      urls.set(key, url);
    }
    return url;
  };
  const result = queue.then(job);
  queue = result.catch(() => undefined);
  return result;
}
