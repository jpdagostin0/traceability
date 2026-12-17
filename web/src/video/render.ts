// Renders a stretch of the timeline frame by frame off screen and encodes it
// with WebCodecs into an MP4 or WebM file (mediabunny muxes).
import {
  BufferTarget,
  canEncodeVideo,
  Mp4OutputFormat,
  Output,
  Quality,
  VideoSample,
  VideoSampleSource,
  WebMOutputFormat,
} from 'mediabunny';
import type { Annotations, Engine } from '../engine/types';
import { formats, frameCount, frameTime, type QualityPreset, type VideoFormat, type VideoSettings, type VideoSize } from './settings';

/** How far a render has got. */
export interface RenderProgress {
  /** Frames encoded so far. */
  done: number;
  /** Frames in the whole render. */
  frames: number;
  /** Milliseconds since the first frame was asked for. */
  elapsed: number;
}

export interface RenderOptions {
  /** Cancels the render. */
  signal: AbortSignal;
  /** Called after every encoded frame. */
  onProgress(progress: RenderProgress): void;
}

/** Milliseconds to wait for the annotation texture to reach the view. */
const textureTimeout = 3000;

/** The formats this browser can encode at `size`, as `VideoEncoder.isConfigSupported` says. */
export async function encodableFormats(size: VideoSize, quality: QualityPreset): Promise<VideoFormat[]> {
  if (typeof VideoEncoder === 'undefined') return [];
  const all = Object.keys(formats) as VideoFormat[];
  const supported = await Promise.all(
    all.map((format) => canEncodeVideo(formats[format].codec, { ...size, quality: new Quality(quality) }).catch(() => false)),
  );
  return all.filter((_, i) => supported[i]);
}

/**
 * Renders `settings` and returns the encoded file. The camera follows the
 * script's camera keyframes when it has any, else stays where it is on
 * screen now. Frames are taken at exact steps of 1/fps, however long each takes.
 * Leaves the playhead where it was; rejects with an `AbortError` when
 * `signal` fires.
 */
export async function renderVideo(engine: Engine, settings: VideoSettings, options: RenderOptions): Promise<Blob> {
  const view = engine.captureView();
  if (!view) throw new Error('The 3D view is not ready yet.');
  const { camera } = view;
  const { start, fps, size } = settings;
  const frames = frameCount(start, settings.end, fps);
  const playhead = engine.getState().time;
  engine.pause();

  const output = new Output({
    format: settings.format === 'mp4' ? new Mp4OutputFormat({ fastStart: 'in-memory' }) : new WebMOutputFormat(),
    target: new BufferTarget(),
  });
  const source = new VideoSampleSource({ codec: formats[settings.format].codec, quality: new Quality(settings.quality) });
  output.addVideoTrack(source, { frameRate: fps });

  const hidden = settings.annotations ? null : await hideAnnotations(engine);
  try {
    await output.start();
    const started = performance.now();
    const render = (index: number) => {
      const time = frameTime(start, fps, index);
      const pixels = engine.renderStillPixels({ time, camera: engine.keyframedCamera(time) ?? camera }, size);
      // Rejections surface when the frame is awaited; until then, keep them quiet.
      pixels.catch(() => undefined);
      return pixels;
    };
    let next = render(0);
    for (let index = 0; index < frames; index++) {
      const pixels = await next;
      options.signal.throwIfAborted();
      // The view renders the next frame while this one encodes.
      if (index + 1 < frames) next = render(index + 1);
      const sample = new VideoSample(pixels.data, {
        format: 'RGBX',
        codedWidth: pixels.width,
        codedHeight: pixels.height,
        timestamp: index / fps,
        duration: 1 / fps,
      });
      try {
        await source.add(sample);
      } finally {
        sample.close();
      }
      options.onProgress({ done: index + 1, frames, elapsed: performance.now() - started });
    }
    source.close();
    await output.finalize();
  } catch (error) {
    if (output.state !== 'finalized' && output.state !== 'canceled') await output.cancel().catch(() => undefined);
    throw error;
  } finally {
    if (hidden) engine.setAnnotations(hidden);
    engine.seek(playhead);
  }

  const buffer = output.target.buffer;
  if (!buffer) throw new Error('The video could not be written.');
  return new Blob([buffer], { type: await output.getMimeType() });
}

/** Clears the user's annotations until the view has the bare texture; returns them for restoring. */
async function hideAnnotations(engine: Engine): Promise<Annotations | null> {
  const saved = engine.getAnnotations();
  if (saved.strokes.length === 0 && saved.labels.length === 0) return null;
  const revision = engine.getState().sceneRevision;
  await new Promise<void>((resolve) => {
    const done = () => {
      clearTimeout(timer);
      unsubscribe();
      resolve();
    };
    const timer = window.setTimeout(done, textureTimeout);
    // The engine bumps the scene revision once a new texture has settled in the view.
    const unsubscribe = engine.subscribe(() => {
      if (engine.getState().sceneRevision !== revision) done();
    });
    engine.setAnnotations({ strokes: [], labels: [] });
  });
  return saved;
}
