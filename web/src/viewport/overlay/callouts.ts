// Floating callouts and the hover tooltip, as HTML over the view canvas.
// Callouts face the camera by construction and follow their anchors through
// the per-frame `CameraMoved` events.
import './overlay.css';
import type { SceneCallout } from '../../engine/types';
import { typeset } from '../annotations/tex';
import { project, type CameraFrame } from './projection';

/** Screen offset of callouts without a world offset, in pixels. */
const defaultOffset = { x: 36, y: -44 };
/** Gap kept between callout boxes when nudging them apart, in pixels. */
const gap = 4;
/** Distance of the tooltip from the pointer, in pixels. */
const tooltipOffset = 14;
const svgNs = 'http://www.w3.org/2000/svg';

interface Placed {
  callout: SceneCallout;
  box: HTMLDivElement;
  line: SVGLineElement;
  dot: SVGCircleElement;
}

/** What the tooltip shows for a point on the model. */
export interface HoverDetails {
  /** Overlay pixels of the pointer. */
  x: number;
  y: number;
  title: string;
  lines: string[];
  /** Nearest annotation text, typeset. */
  note: string | null;
}

/** The callouts and the hover tooltip over the view. */
export class CalloutOverlay {
  private readonly root = document.createElement('div');
  private readonly svg = document.createElementNS(svgNs, 'svg');
  private readonly boxes = document.createElement('div');
  private readonly tooltip = document.createElement('div');
  private placed: Placed[] = [];
  private key = '';
  private camera: CameraFrame | null = null;
  private highlighted: number | null = null;
  private scheduled = false;

  constructor(private readonly host: HTMLElement) {
    this.root.className = 'pl-callouts';
    this.svg.classList.add('pl-callouts-leaders');
    this.boxes.className = 'pl-callouts-boxes';
    this.tooltip.className = 'pl-hover-tooltip';
    this.tooltip.hidden = true;
    this.tooltip.setAttribute('role', 'tooltip');
    this.root.append(this.svg, this.boxes, this.tooltip);
    host.append(this.root);
    new ResizeObserver(() => this.schedule()).observe(host);
  }

  /** Replaces the callouts; a no-op when they did not change. */
  setCallouts(callouts: SceneCallout[]) {
    const key = JSON.stringify(callouts);
    if (key === this.key) return;
    this.key = key;
    if (this.placed.length !== callouts.length) {
      this.build(callouts);
    } else {
      // Typesetting is the expensive part: redo only the texts that changed.
      this.placed.forEach((p, i) => {
        const next = callouts[i]!;
        if (next.text !== p.callout.text) typeset(p.box, next.text);
        p.box.classList.toggle('auto', next.auto);
        p.callout = next;
        this.style(p);
      });
    }
    this.schedule();
  }

  /** Re-projects the callouts for a camera move. */
  setCamera(camera: CameraFrame) {
    this.camera = camera;
    this.schedule();
  }

  /** The callouts in frame order, for hover hit tests. */
  getCallouts(): readonly SceneCallout[] {
    return this.placed.map((p) => p.callout);
  }

  /** Emphasises callout `index`, or none. */
  highlight(index: number | null) {
    if (index === this.highlighted) return;
    if (this.highlighted !== null) this.placed[this.highlighted]?.box.classList.remove('highlight');
    this.highlighted = index;
    if (index !== null) this.placed[index]?.box.classList.add('highlight');
  }

  /** Shows the tooltip next to the pointer, or hides it for null. */
  showTooltip(details: HoverDetails | null) {
    if (!details) {
      this.tooltip.hidden = true;
      return;
    }
    const title = document.createElement('div');
    title.className = 'fw-semibold';
    title.textContent = details.title;
    const rows = details.lines.map((line) => {
      const row = document.createElement('div');
      row.className = 'text-body-secondary';
      row.textContent = line;
      return row;
    });
    this.tooltip.replaceChildren(title, ...rows);
    if (details.note) {
      const note = document.createElement('div');
      note.className = 'pl-hover-note';
      typeset(note, details.note);
      this.tooltip.append(note);
    }
    this.tooltip.hidden = false;
    const width = this.host.clientWidth;
    const height = this.host.clientHeight;
    const box = this.tooltip.getBoundingClientRect();
    const x =
      details.x + tooltipOffset + box.width > width ? details.x - tooltipOffset - box.width : details.x + tooltipOffset;
    const y = Math.min(Math.max(4, details.y + tooltipOffset), Math.max(4, height - box.height - 4));
    this.tooltip.style.transform = `translate(${Math.max(4, x)}px, ${y}px)`;
  }

  private build(callouts: SceneCallout[]) {
    this.highlighted = null;
    this.svg.replaceChildren();
    this.boxes.replaceChildren();
    this.placed = callouts.map((callout, index) => {
      const box = document.createElement('div');
      box.className = callout.auto ? 'pl-callout auto' : 'pl-callout';
      box.dataset.index = String(index);
      typeset(box, callout.text);
      box.addEventListener('pointerenter', () => this.highlight(index));
      box.addEventListener('pointerleave', () => this.highlight(null));
      const line = document.createElementNS(svgNs, 'line');
      const dot = document.createElementNS(svgNs, 'circle');
      dot.setAttribute('r', '3');
      this.svg.append(line, dot);
      this.boxes.append(box);
      const placed = { callout, box, line, dot };
      this.style(placed);
      return placed;
    });
  }

  private style({ callout, box, line, dot }: Placed) {
    const color = callout.color ?? '';
    box.style.borderColor = color;
    line.style.stroke = color;
    dot.style.fill = color;
  }

  private schedule() {
    if (this.scheduled) return;
    this.scheduled = true;
    requestAnimationFrame(() => {
      this.scheduled = false;
      this.layout();
    });
  }

  /** Positions every callout at its projected spot, then nudges overlapping boxes down. */
  private layout() {
    const width = this.host.clientWidth;
    const height = this.host.clientHeight;
    this.svg.setAttribute('viewBox', `0 0 ${width} ${height}`);
    const camera = this.camera;
    const spots = this.placed.map((p) => {
      const anchor = camera && project(camera, p.callout.anchor, width, height);
      if (!camera || !anchor) return null;
      const offset = p.callout.offset;
      const text = offset
        ? project(camera, [0, 1, 2].map((i) => p.callout.anchor[i]! + offset[i]!) as [number, number, number], width, height)
        : { x: anchor.x + defaultOffset.x, y: anchor.y + defaultOffset.y, depth: anchor.depth };
      if (!text) return null;
      const w = p.box.offsetWidth;
      const h = p.box.offsetHeight;
      // The box hangs off the side of the text point facing away from the
      // anchor, kept inside the overlay.
      const hang = text.x >= anchor.x ? text.x : text.x - w;
      const left = Math.min(Math.max(hang, 2), Math.max(2, width - w - 2));
      return { anchor, left, top: text.y - h / 2, w, h, text };
    });

    const order = spots.map((_, i) => i).filter((i) => spots[i]).sort((a, b) => spots[a]!.top - spots[b]!.top);
    const taken: { left: number; top: number; w: number; h: number }[] = [];
    for (const i of order) {
      const spot = spots[i]!;
      for (const other of taken) {
        const overlapX = spot.left < other.left + other.w + gap && other.left < spot.left + spot.w + gap;
        const overlapY = spot.top < other.top + other.h + gap && other.top < spot.top + spot.h + gap;
        if (overlapX && overlapY) spot.top = other.top + other.h + gap;
      }
      taken.push(spot);
    }

    this.placed.forEach((p, i) => {
      const spot = spots[i];
      const visible = !!spot && spot.top < height && spot.top + spot.h > 0;
      p.box.hidden = !visible;
      p.line.style.display = visible ? '' : 'none';
      p.dot.style.display = visible ? '' : 'none';
      if (!spot || !visible) return;
      p.box.style.transform = `translate(${Math.round(spot.left)}px, ${Math.round(spot.top)}px)`;
      // The leader meets the box edge nearer the anchor.
      const endX = Math.min(Math.max(spot.anchor.x, spot.left), spot.left + spot.w);
      const endY = spot.top + spot.h / 2;
      p.line.setAttribute('x1', String(spot.anchor.x));
      p.line.setAttribute('y1', String(spot.anchor.y));
      p.line.setAttribute('x2', String(endX));
      p.line.setAttribute('y2', String(endY));
      p.dot.setAttribute('cx', String(spot.anchor.x));
      p.dot.setAttribute('cy', String(spot.anchor.y));
    });
  }
}
