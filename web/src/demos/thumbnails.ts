import { createStore, get, set } from 'idb-keyval';
import type { CameraPose, Engine } from '../engine/types';
import { renderPoster, svgBlob } from '../poster';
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

/** Whether the engine can render stills; without, thumbnails are SVG posters. */
const viewDown = (engine: Engine) => ['unsupported', 'failed'].includes(engine.getState().status);

/** A digest of everything that changes the picture: the scene, its files, the moment, the size, the theme and the renderer. */
async function cacheKey(chapter: Chapter, content: ChapterContent, dark: boolean, poster: boolean): Promise<string> {
  const encoder = new TextEncoder();
  const parts = [
    encoder.encode(content.lua),
    ...content.files.flatMap((file) => [encoder.encode(`\0${file.path}\0`), file.data]),
    encoder.encode(JSON.stringify([chapter.meta.thumbnail, thumbnailSize, dark, poster])),
  ];
  const bytes = new Uint8Array(await new Blob(parts as BlobPart[]).arrayBuffer());
  const digest = new Uint8Array(await crypto.subtle.digest('SHA-256', bytes));
  return `${chapter.series}/${chapter.slug}|${Array.from(digest.slice(0, 12), (b) => b.toString(16).padStart(2, '0')).join('')}`;
}

/**
 * Renders the still with the chapter's scene in the engine, or its SVG
 * poster without WebGPU; never returns a picture of another scene.
 */
async function render(engine: Engine, chapter: Chapter, content: ChapterContent, dark: boolean): Promise<Blob> {
  const scene = chapterScene(chapter, content);
  await engineLease.show(engine, scene);
  const { time, camera } = chapter.meta.thumbnail;
  const pose = camera ?? engine.keyframedCamera(time) ?? fallbackCamera;
  const poster = async () => svgBlob((await renderPoster(engine, { time, camera: pose, ...thumbnailSize, mode: dark ? 'dark' : 'light' })).svg);
  // The view may turn out unavailable while the still waits for it.
  const blob = viewDown(engine)
    ? await poster()
    : await engine.renderStill({ time, camera: pose }, thumbnailSize).catch((error: unknown) => {
        if (viewDown(engine)) return poster();
        throw error;
      });
  if (engineLease.shown() !== scene.key) throw new Error('Another scene took the engine.');
  return blob;
}

async function fetchThumbnail(engine: Engine, chapter: Chapter, content: ChapterContent, dark: boolean, key: string): Promise<string> {
  const stored = await get<Blob>(key, database).catch(() => undefined);
  if (stored) return URL.createObjectURL(stored);
  const blob = await render(engine, chapter, content, dark);
  // Storage may be full or unavailable; the picture still shows this time.
  await set(key, blob, database).catch(() => undefined);
  return URL.createObjectURL(blob);
}

/**
 * An object URL of the chapter's gallery picture: from memory, from
 * IndexedDB, or rendered by the engine at `meta.thumbnail` (an SVG poster
 * without WebGPU). Renders run one at a time; `signal` drops the ones still
 * waiting.
 */
export function thumbnail(engine: Engine, chapter: Chapter, dark: boolean, signal: AbortSignal): Promise<string> {
  const job = async () => {
    signal.throwIfAborted();
    const content = await loadChapter(chapter);
    const key = await cacheKey(chapter, content, dark, viewDown(engine));
    let url = urls.get(key);
    if (!url) {
      url = fetchThumbnail(engine, chapter, content, dark, key);
      url.catch(() => urls.delete(key));
      urls.set(key, url);
    }
    return url;
  };
  const result = queue.then(job);
  queue = result.catch(() => undefined);
  return result;
}
