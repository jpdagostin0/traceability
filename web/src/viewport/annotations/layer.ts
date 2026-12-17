// The annotation layer: a square element standing for the model's UV square,
// holding user strokes and typeset labels, rasterised into the model texture.
import 'katex/dist/katex.min.css';
import './annotations.css';
import { palettes } from '../../theme/monokai';
import { createRasterizer, type RasterMode, type Rasterizer } from './raster';
import type { Annotations } from '../../engine/types';
import { drawDot, drawSegment, drawStroke, setPen, type Stroke, type UV } from './strokes';
import { typeset } from './tex';

export type { UV } from './strokes';

/** A label pinned at a UV position; `$...$` is typeset as TeX. */
export interface LayerLabel {
  u: number;
  v: number;
  text: string;
}

export interface AnnotationLayerOptions {
  /** Side of the square in CSS and texture pixels. */
  size?: number;
  raster?: RasterMode | 'auto';
  /** Receives every new raster: `size` x `size` RGBA rows, top row first. */
  onRaster(size: number, rgba: Uint8ClampedArray): void;
}

/** Labels this close to a vertical edge are repeated past it, for surfaces closing in `u`. */
const wrapMargin = 0.2;

export class AnnotationLayer {
  readonly size: number;
  readonly mode: RasterMode;
  private readonly surface = document.createElement('div');
  private readonly strokeCanvas = document.createElement('canvas');
  private readonly strokeCtx: CanvasRenderingContext2D;
  private readonly scriptLabels = document.createElement('div');
  private readonly userLabels = document.createElement('div');
  private readonly rasterizer: Rasterizer;
  // Session only: a reload starts with a clean model (share links restore annotations).
  private user: Annotations = { strokes: [], labels: [] };
  private readonly changed = new Set<() => void>();
  private scriptKey = '';
  private dark: boolean | null = null;
  private drawing: { stroke: Stroke; last: UV | null } | null = null;

  constructor(options: AnnotationLayerOptions) {
    this.size = options.size ?? 1024;
    const px = `${this.size}px`;
    this.surface.className = 'pl-annotations';
    Object.assign(this.surface.style, { width: px, height: px });
    this.strokeCanvas.className = 'pl-annotations-strokes';
    this.strokeCanvas.width = this.size;
    this.strokeCanvas.height = this.size;
    // A GPU-backed canvas inside an HTML-in-Canvas subtree stays blank in
    // Chrome and blanks the snapshot around it; a CPU-backed one draws.
    this.strokeCtx = this.strokeCanvas.getContext('2d', { willReadFrequently: true })!;
    this.surface.append(this.strokeCanvas, this.scriptLabels, this.userLabels);
    this.setDark(true);

    this.rasterizer = createRasterizer(this.surface, this.size, options.raster ?? 'auto', (rgba) =>
      options.onRaster(this.size, rgba),
    );
    this.mode = this.rasterizer.mode;
    this.redrawStrokes();
    this.renderUserLabels();
    this.rasterizer.invalidate(true);
  }

  setDark(dark: boolean) {
    if (dark === this.dark) return;
    this.dark = dark;
    const palette = dark ? palettes.dark : palettes.light;
    // Labels sit on whatever colour the surface has; a solid chip keeps them legible.
    this.surface.style.setProperty('--pl-label-background', `${palette.background}e6`);
    this.surface.style.setProperty('--pl-label-color', palette.foreground);
    this.surface.style.setProperty('--pl-label-border', palette.border);
    this.rasterizer?.invalidate();
  }

  /** Replaces the labels declared by the script; a no-op when they did not change. */
  setScriptLabels(labels: LayerLabel[]) {
    const key = JSON.stringify(labels);
    if (key === this.scriptKey) return;
    this.scriptKey = key;
    this.renderLabels(this.scriptLabels, labels);
    this.rasterizer.invalidate(true);
  }

  beginStroke(at: UV, pen: { color: string; width: number }) {
    const stroke: Stroke = { color: pen.color, width: pen.width, points: [at.u, at.v] };
    this.user.strokes.push(stroke);
    this.drawing = { stroke, last: at };
    setPen(this.strokeCtx, stroke);
    drawDot(this.strokeCtx, this.size, at);
    this.rasterizer.invalidate();
  }

  /** Extends the current stroke; `null` means the pointer left the model. */
  extendStroke(at: UV | null) {
    const drawing = this.drawing;
    if (!drawing) return;
    if (!at) {
      if (drawing.last) drawing.stroke.points.push(Number.NaN, Number.NaN);
      drawing.last = null;
      return;
    }
    drawing.stroke.points.push(at.u, at.v);
    setPen(this.strokeCtx, drawing.stroke);
    if (!drawing.last || !drawSegment(this.strokeCtx, this.size, drawing.last, at)) {
      drawDot(this.strokeCtx, this.size, at);
    }
    drawing.last = at;
    this.rasterizer.invalidate();
  }

  endStroke() {
    if (!this.drawing) return;
    this.drawing = null;
    this.notify();
  }

  addLabel(at: UV, text: string, color: string) {
    this.user.labels.push({ u: at.u, v: at.v, text, color });
    this.renderUserLabels();
    this.notify();
    this.rasterizer.invalidate(true);
  }

  /** Removes everything the user drew; script labels stay. */
  clear() {
    this.drawing = null;
    this.user.strokes = [];
    this.user.labels = [];
    this.redrawStrokes();
    this.renderUserLabels();
    this.notify();
    this.rasterizer.invalidate();
  }

  /** A deep copy of what the user drew. */
  getUser(): Annotations {
    return {
      strokes: this.user.strokes.map((stroke) => ({ ...stroke, points: [...stroke.points] })),
      labels: this.user.labels.map((label) => ({ ...label })),
    };
  }

  /** Replaces what the user drew. */
  setUser(annotations: Annotations) {
    this.drawing = null;
    this.user = {
      strokes: annotations.strokes.map((stroke) => ({ ...stroke, points: [...stroke.points] })),
      labels: annotations.labels.map((label) => ({ ...label })),
    };
    this.redrawStrokes();
    this.renderUserLabels();
    this.notify();
    this.rasterizer.invalidate(true);
  }

  /** Calls `listener` after every finished change: stroke end, label, clear, replace. */
  subscribe(listener: () => void): () => void {
    this.changed.add(listener);
    return () => this.changed.delete(listener);
  }

  private notify() {
    this.changed.forEach((listener) => listener());
  }

  private redrawStrokes() {
    this.strokeCtx.clearRect(0, 0, this.size, this.size);
    for (const stroke of this.user.strokes) drawStroke(this.strokeCtx, this.size, stroke);
  }

  private renderUserLabels() {
    this.renderLabels(this.userLabels, this.user.labels);
  }

  private renderLabels(container: HTMLElement, labels: (LayerLabel & { color?: string })[]) {
    container.replaceChildren();
    for (const label of labels) {
      const shifts = [0];
      if (label.u < wrapMargin) shifts.push(1);
      if (label.u > 1 - wrapMargin) shifts.push(-1);
      for (const shift of shifts) {
        const element = document.createElement('div');
        element.className = 'pl-annotations-label';
        element.style.left = `${(label.u + shift) * 100}%`;
        element.style.top = `${label.v * 100}%`;
        if (label.color) element.style.borderColor = label.color;
        typeset(element, label.text);
        container.append(element);
      }
    }
  }
}
