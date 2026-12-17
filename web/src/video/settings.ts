// What a video render is asked for, and the frames that follows from it.

/** Output container and the codec used in it. */
export type VideoFormat = 'mp4' | 'webm';

/** Encoder quality, as mediabunny's `Quality` presets. */
export type QualityPreset = 'low' | 'medium' | 'high' | 'very-high';

/** Output size in pixels. */
export interface VideoSize {
  width: number;
  height: number;
}

/** Everything a render needs besides the engine. */
export interface VideoSettings {
  /** Seconds on the timeline; `end` is exclusive. */
  start: number;
  end: number;
  fps: number;
  size: VideoSize;
  format: VideoFormat;
  quality: QualityPreset;
  /** Keep what the user drew on the model in the video. */
  annotations: boolean;
}

/** Each format's menu label, WebCodecs codec and file extension. */
export const formats: Record<VideoFormat, { label: string; codec: 'avc' | 'vp9'; extension: string }> = {
  mp4: { label: 'MP4 (H.264)', codec: 'avc', extension: 'mp4' },
  webm: { label: 'WebM (VP9)', codec: 'vp9', extension: 'webm' },
};

/** Menu labels of the quality presets. */
export const qualities: Record<QualityPreset, string> = {
  low: 'Low (small file)',
  medium: 'Medium',
  high: 'High',
  'very-high': 'Very high (large file)',
};

/** Fixed resolutions offered next to the viewport's own size. */
export const sizePresets: VideoSize[] = [
  { width: 1280, height: 720 },
  { width: 1920, height: 1080 },
  { width: 3840, height: 2160 },
];

/** Frame rate the dialog starts with. */
export const defaultFps = 24;
/** Highest frame rate the dialog accepts. */
export const maxFps = 120;

/** Encoders subsample chroma 2x2, so both sides must be even. */
export function evenSize(width: number, height: number): VideoSize {
  const even = (n: number) => Math.max(2, 2 * Math.round(n / 2));
  return { width: even(width), height: even(height) };
}

/** Frames in `[start, end)` at `fps`; always at least one. */
export function frameCount(start: number, end: number, fps: number): number {
  return Math.max(1, Math.round((end - start) * fps));
}

/** Timeline time of frame `index`: exact steps of 1/fps, independent of wall time. */
export function frameTime(start: number, fps: number, index: number): number {
  return start + index / fps;
}

/** Why `settings` cannot be rendered, or null when they can. */
export function validate(settings: VideoSettings, duration: number): string | null {
  const { start, end, fps } = settings;
  if (!Number.isFinite(fps) || fps < 1 || fps > maxFps) return `The frame rate must be between 1 and ${maxFps}.`;
  if (!Number.isFinite(start) || !Number.isFinite(end)) return 'Start and end must be numbers.';
  if (start < 0 || end > duration + 1e-9) return `The range must lie within 0 to ${duration} s.`;
  if (end <= start && duration > 0) return 'The end must come after the start.';
  return null;
}

/** File name for the video of a script called `title`. */
export function fileName(title: string, format: VideoFormat): string {
  const slug =
    title
      .toLowerCase()
      .replace(/[^a-z0-9]+/g, '-')
      .replace(/^-|-$/g, '') || 'video';
  return `${slug}.${formats[format].extension}`;
}
