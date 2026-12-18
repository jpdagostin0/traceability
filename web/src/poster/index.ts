// Scene posters: the script's frame at a time drawn as SVG (or PNG) without
// the view, so they work before the 5 MB renderer loads and without WebGPU.
import type { CameraPose, Engine, Stroke } from '../engine/types';
import { palettes } from '../theme/monokai';
import type { ColorMode } from '../theme/themes';
import { decodePosterFrame } from './frame';
import { renderPosterSvg, type Poster } from './svg';

export type { Poster } from './svg';

/** What to draw: the moment, the camera and the picture. */
export interface PosterRequest {
  time: number;
  /** Used when the script's keyframes give none; null frames the scene as the view does. */
  camera: CameraPose | null;
  width: number;
  height: number;
  /** Colours of the theme the view would show. */
  mode: ColorMode;
  /** The user's strokes on the model, drawn with the script's. */
  strokes?: Stroke[];
  /** Replaces the script's `t.description` in the SVG's `<desc>`. */
  description?: string | null;
}

/** The engine's scene at `request.time` as an SVG poster. Rejects when the script fails there. */
export async function renderPoster(engine: Engine, request: PosterRequest): Promise<Poster> {
  const frame = decodePosterFrame(await engine.scriptFrame(request.time));
  const palette = palettes[request.mode];
  // The frame waited for the script to load, so its info is the one drawn.
  const info = engine.getState().info;
  return renderPosterSvg(frame, {
    width: Math.max(1, Math.round(request.width)),
    height: Math.max(1, Math.round(request.height)),
    camera: request.camera,
    background: palette.background,
    grid: palette.comment,
    strokes: request.strokes,
    title: info && info.title !== 'Untitled' ? info.title : null,
    description: request.description || info?.description,
  });
}

/** An SVG document as a Blob. */
export const svgBlob = (svg: string) => new Blob([svg], { type: 'image/svg+xml' });

/** Rasterises an SVG poster to a PNG of `width` x `height` through an offscreen canvas. */
export async function posterPng(svg: string, width: number, height: number): Promise<Blob> {
  const url = URL.createObjectURL(svgBlob(svg));
  try {
    const image = new Image(width, height);
    image.src = url;
    await image.decode();
    const canvas = document.createElement('canvas');
    canvas.width = width;
    canvas.height = height;
    canvas.getContext('2d')!.drawImage(image, 0, 0, width, height);
    return await new Promise<Blob>((resolve, reject) =>
      canvas.toBlob((blob) => (blob ? resolve(blob) : reject(new Error('The preview could not be encoded as PNG.'))), 'image/png'),
    );
  } finally {
    URL.revokeObjectURL(url);
  }
}
