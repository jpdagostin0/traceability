// The annotation layer: a square element standing for the model's UV square,
// holding strokes and typeset labels, rasterised into the model texture.
// Script strokes and labels come from the frame; what the user draws is
// written into the script as code and shown as pending until the reloaded
// script draws it, or kept as a session annotation when no editor takes it.
import 'katex/dist/katex.min.css';
import './annotations.css';
import { palettes } from '../../theme/monokai';
import { createRasterizer, type RasterMode, type Rasterizer } from './raster';
import type { Annotations, Pen, SceneLabel } from '../../engine/types';
import { drawDot, drawSegment, drawStroke, setPen, type Stroke, type UV } from './strokes';
import { typeset } from './tex';

export interface AnnotationLayerOptions {
  /** The rasteriser to use; `auto` prefers HTML-in-Canvas. */
  raster?: RasterMode | 'auto';
  /** Receives every new raster: `size` x `size` RGBA rows, top row first. */
  onRaster(size: number, rgba: Uint8ClampedArray): void;
}

/** Side of the square in CSS and texture pixels. */
const textureSize = 1024;
/** Labels this close to a vertical edge are repeated past it, for surfaces closing in `u`. */
const wrapMargin = 0.2;

/** Strokes and labels on the model, rasterised into its texture on every change. */
export class AnnotationLayer {
  private readonly size = textureSize;
  private readonly surface = document.createElement('div');
  private readonly scriptStrokeCanvas = document.createElement('canvas');
  private readonly scriptStrokeCtx: CanvasRenderingContext2D;
  private readonly strokeCanvas = document.createElement('canvas');
  private readonly strokeCtx: CanvasRenderingContext2D;
  private readonly scriptLabels = document.createElement('div');
  private readonly userLabels = document.createElement('div');
  private readonly rasterizer: Rasterizer;
  // Session only: a reload starts with a clean model (share links restore annotations).
  private user: Annotations = { strokes: [], labels: [] };
  private readonly changed = new Set<() => void>();
  private scriptKey = '';
  private scriptStrokesKey = '';
  private scriptLabelList: SceneLabel[] = [];
  private highlighted: number | null = null;
  /** Whether the pending raster only moved the hover highlight. */
  private transient = false;
  /** A raster has been asked for since the last `takeTransient`. */
  private dirty = false;
  /** Written into the script, shown until the reloaded script draws them. */
  private pending: Annotations = { strokes: [], labels: [] };
  private dark: boolean | null = null;
  private drawing: { stroke: Stroke; last: UV | null } | null = null;

  constructor(options: AnnotationLayerOptions) {
    const px = `${this.size}px`;
    this.surface.className = 'pl-annotations';
    Object.assign(this.surface.style, { width: px, height: px });
    for (const canvas of [this.scriptStrokeCanvas, this.strokeCanvas]) {
      canvas.className = 'pl-annotations-strokes';
      canvas.width = this.size;
      canvas.height = this.size;
    }
    // A GPU-backed canvas inside an HTML-in-Canvas subtree stays blank in
    // Chrome and blanks the snapshot around it; a CPU-backed one draws.
    this.scriptStrokeCtx = this.scriptStrokeCanvas.getContext('2d', { willReadFrequently: true })!;
    this.strokeCtx = this.strokeCanvas.getContext('2d', { willReadFrequently: true })!;
    this.surface.append(this.scriptStrokeCanvas, this.strokeCanvas, this.scriptLabels, this.userLabels);
    this.setDark(true);

    this.rasterizer = createRasterizer(this.surface, this.size, options.raster ?? 'auto', (rgba) =>
      options.onRaster(this.size, rgba),
    );
    this.redrawStrokes();
    this.renderUserLabels();
    this.invalidate(true);
  }

  /** Restyles the labels for the colour mode. */
  setDark(dark: boolean) {
    if (dark === this.dark) return;
    this.dark = dark;
    const palette = dark ? palettes.dark : palettes.light;
    // Labels sit on whatever colour the surface has; a solid chip keeps them legible.
    this.surface.style.setProperty('--pl-label-background', `${palette.background}e6`);
    this.surface.style.setProperty('--pl-label-color', palette.foreground);
    this.surface.style.setProperty('--pl-label-border', palette.border);
    // Unset while the constructor applies the first mode.
    this.rasterizer?.invalidate();
    this.transient = false;
  }

  /** Replaces the labels declared by the script; a no-op when they did not change. */
  setScriptLabels(labels: SceneLabel[]) {
    const key = JSON.stringify(labels);
    if (key === this.scriptKey) return;
    this.scriptKey = key;
    this.scriptLabelList = labels;
    this.highlighted = null;
    this.renderLabels(this.scriptLabels, labels);
    if (this.pending.labels.length) {
      this.pending.labels = [];
      this.renderUserLabels();
    }
    this.invalidate(true);
  }

  /** Replaces the strokes drawn by the script; a no-op when they did not change. */
  setScriptStrokes(strokes: Stroke[]) {
    const key = JSON.stringify(strokes);
    if (key === this.scriptStrokesKey) return;
    this.scriptStrokesKey = key;
    this.scriptStrokeCtx.clearRect(0, 0, this.size, this.size);
    for (const stroke of strokes) drawStroke(this.scriptStrokeCtx, this.size, stroke);
    if (this.pending.strokes.length) {
      this.pending.strokes = [];
      this.redrawStrokes();
    }
    this.invalidate();
  }

  /** The script labels, in frame order. */
  getScriptLabels(): readonly SceneLabel[] {
    return this.scriptLabelList;
  }

  /** Emphasises script label `index` (hovered), or none. */
  highlightScriptLabel(index: number | null) {
    if (index === this.highlighted) return;
    this.highlighted = index;
    this.renderLabels(this.scriptLabels, this.scriptLabelList, index);
    this.invalidate(false, true);
  }

  /** Starts a user stroke at `at` with `pen`. */
  beginStroke(at: UV, pen: Pen) {
    const stroke: Stroke = { color: pen.color, width: pen.width, points: [at.u, at.v] };
    this.user.strokes.push(stroke);
    this.drawing = { stroke, last: at };
    setPen(this.strokeCtx, stroke);
    drawDot(this.strokeCtx, this.size, at);
    this.invalidate();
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
    this.invalidate();
  }

  /**
   * Finishes the current stroke. `toCode` decides whether it went into the
   * script (then it shows as pending) or stays a session annotation.
   */
  endStroke(toCode: (stroke: Stroke) => boolean) {
    const drawing = this.drawing;
    if (!drawing) return;
    this.drawing = null;
    if (toCode(drawing.stroke)) {
      this.user.strokes = this.user.strokes.filter((stroke) => stroke !== drawing.stroke);
      this.pending.strokes.push(drawing.stroke);
    } else {
      this.notify();
    }
  }

  /** Adds a user label; `inScript` when its code went into the script, so it shows as pending. */
  addLabel(at: UV, text: string, color: string, inScript: boolean) {
    (inScript ? this.pending : this.user).labels.push({ u: at.u, v: at.v, text, color });
    this.renderUserLabels();
    if (!inScript) this.notify();
    this.invalidate(true);
  }

  /** Removes everything the user drew outside the script; script annotations stay. */
  clear() {
    this.drawing = null;
    this.user.strokes = [];
    this.user.labels = [];
    this.pending = { strokes: [], labels: [] };
    this.redrawStrokes();
    this.renderUserLabels();
    this.notify();
    this.invalidate();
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
    this.invalidate(true);
  }

  /**
   * True when the rasters since the last call only changed a hover
   * highlight, which does not make cached stills stale.
   */
  takeTransient(): boolean {
    const transient = this.transient;
    this.transient = false;
    this.dirty = false;
    return transient;
  }

  /** Calls `listener` after every finished change: stroke end, label, clear, replace. */
  subscribe(listener: () => void): () => void {
    this.changed.add(listener);
    return () => this.changed.delete(listener);
  }

  private invalidate(fonts = false, transient = false) {
    this.transient = transient && (this.transient || !this.dirty);
    this.dirty = true;
    this.rasterizer.invalidate(fonts);
  }

  private notify() {
    this.changed.forEach((listener) => listener());
  }

  private redrawStrokes() {
    this.strokeCtx.clearRect(0, 0, this.size, this.size);
    for (const stroke of [...this.user.strokes, ...this.pending.strokes]) drawStroke(this.strokeCtx, this.size, stroke);
  }

  private renderUserLabels() {
    this.renderLabels(this.userLabels, [...this.user.labels, ...this.pending.labels]);
  }

  private renderLabels(container: HTMLElement, labels: SceneLabel[], highlight: number | null = null) {
    container.replaceChildren();
    for (const [index, label] of labels.entries()) {
      const shifts = [0];
      if (label.u < wrapMargin) shifts.push(1);
      if (label.u > 1 - wrapMargin) shifts.push(-1);
      for (const shift of shifts) {
        const element = document.createElement('div');
        element.className = index === highlight ? 'pl-annotations-label highlight' : 'pl-annotations-label';
        element.style.left = `${(label.u + shift) * 100}%`;
        element.style.top = `${label.v * 100}%`;
        if (label.color) element.style.borderColor = label.color;
        typeset(element, label.text);
        container.append(element);
      }
    }
  }
}
