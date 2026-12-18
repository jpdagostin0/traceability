import { getFontEmbedCSS, toSvg } from 'html-to-image';
import { jsPDF } from 'jspdf';
import type { Engine, ViewSpec } from '../engine/types';
import { aspect } from '../latex/view';
import { maxStillWidth, requestStill } from '../latex/stills';
import { setPaletteVariables } from '../theme/colorMode';
import { palettes } from '../theme/monokai';
import { slug } from './format';

/** A4 portrait with 20 mm margins. */
const paper = { width: 210, height: 297, margin: 20 };
const textWidth = paper.width - 2 * paper.margin;
const textHeight = paper.height - 2 * paper.margin;

/** CSS width the page is laid out at; with the 17 px body text this prints at about 11 pt. */
const layoutWidth = 760;
const pxPerMm = layoutWidth / textWidth;
/** Rasterised at about 200 dpi. */
const dpi = 200;
const pixelRatio = ((textWidth / 25.4) * dpi) / layoutWidth;

/** What goes into the PDF besides the page. */
export interface PdfOptions {
  /** An answer key for the WeBWorK problems, at the end of the document. */
  answers: boolean;
}

/** How far `typesetPdf` is: rendering the figures' stills, then rasterising pages. */
export interface PdfProgress {
  phase: 'views' | 'pages';
  done: number;
  total: number;
}

/** A file name from the document's `\title`, or `document.pdf`. */
export function pdfFileName(source: string): string {
  const title = /\\title\s*\{((?:[^{}]|\{[^{}]*\})*)\}/.exec(source)?.[1] ?? '';
  const plain = title
    .replace(/\\[A-Za-z]+\s*/g, ' ')
    .replace(/[{}$\\~]/g, ' ')
    .normalize('NFKD')
    .replace(/[\u0300-\u036f]/g, '');
  return `${slug(plain) || 'document'}.pdf`;
}

/** Off-screen host for the print copy, in the light theme whatever the UI shows. */
function printHost(): HTMLElement {
  const host = document.createElement('div');
  host.className = 'tex-print';
  host.dataset.bsTheme = 'light';
  host.style.width = `${layoutWidth}px`;
  setPaletteVariables(host.style, palettes.light);
  document.body.append(host);
  return host;
}

/** Swaps every figure's on-screen still for one rendered at print resolution. */
async function printStills(engine: Engine, page: HTMLElement, onProgress: (p: PdfProgress) => void) {
  const boxes = [...page.querySelectorAll<HTMLElement>('.tex-pview-box')];
  const revision = engine.getState().sceneRevision;
  let done = 0;
  onProgress({ phase: 'views', done, total: boxes.length });
  await Promise.all(
    boxes.map(async (box) => {
      const spec = JSON.parse(box.dataset.view ?? 'null') as ViewSpec | null;
      const fraction = Number(box.dataset.width) || 0.8;
      if (!spec) return;
      const width = Math.min(maxStillWidth, Math.round(fraction * textWidth * (dpi / 25.4)));
      try {
        const url = await requestStill(engine, spec, { width, height: Math.round(width * aspect) }, revision);
        const image = new Image();
        image.className = 'tex-pview-image';
        image.src = url;
        await image.decode();
        box.replaceChildren(image);
      } catch {
        // The clone keeps whatever the page showed: the error box or the last still.
      }
      onProgress({ phase: 'views', done: ++done, total: boxes.length });
    }),
  );
}

/** WeBWorK problems print as a hardcopy; their code loads only for pages that have some. */
async function printProblems(engine: Engine, page: HTMLElement, options: PdfOptions) {
  if (!page.querySelector('[data-pg-shown]')) return;
  const print = await import('../webwork/print');
  print.printProblems(page, engine, options.answers);
}

const headings = new Set(['H1', 'H2', 'H3', 'H4']);

/**
 * Page breaks in CSS pixels from the top of `page`: only between its top-level
 * blocks, keeping a heading with what follows it. A block taller than a page
 * is cut where the page is full.
 */
function pageBreaks(page: HTMLElement): number[] {
  const height = textHeight * pxPerMm;
  const origin = page.getBoundingClientRect().top;
  const blocks = [...page.children]
    .map((element) => {
      const box = element.getBoundingClientRect();
      return { top: box.top - origin, bottom: box.bottom - origin, heading: headings.has(element.tagName) };
    })
    .filter((b) => b.bottom > b.top);
  // Halfway through the gap above block `i`, so no edge of either neighbour bleeds across.
  const gap = (i: number) => (i > 0 ? (blocks[i - 1].bottom + blocks[i].top) / 2 : blocks[i].top);
  const breaks = [0];
  let start = 0;
  blocks.forEach((block, i) => {
    while (block.bottom - start > height) {
      let at = gap(i);
      if (i > 0 && blocks[i - 1].heading && blocks[i - 1].top > start) at = gap(i - 1);
      if (at <= start) at = start + height;
      breaks.push(at);
      start = at;
    }
  });
  const end = blocks.length ? blocks[blocks.length - 1].bottom : 0;
  breaks.push(Math.max(end, start + 1));
  return breaks;
}

/**
 * Rasterises `height` CSS pixels of `page` from `top`. html-to-image only
 * builds the SVG: its own canvas is GPU-backed, and some GPU drivers read
 * those back blank, so the pixels go through a CPU canvas instead.
 */
async function rasterise(page: HTMLElement, top: number, height: number, fontEmbedCSS: string) {
  const svg = await toSvg(page, {
    width: layoutWidth,
    height,
    fontEmbedCSS,
    style: { transform: `translateY(${-top}px)`, margin: '0' },
  });
  const image = new Image();
  image.src = svg;
  await image.decode();
  const canvas = document.createElement('canvas');
  canvas.width = Math.round(layoutWidth * pixelRatio);
  canvas.height = Math.round(height * pixelRatio);
  const ctx = canvas.getContext('2d', { willReadFrequently: true })!;
  ctx.fillStyle = '#ffffff';
  ctx.fillRect(0, 0, canvas.width, canvas.height);
  ctx.drawImage(image, 0, 0, canvas.width, canvas.height);
  return canvas;
}

/**
 * Builds an A4 PDF of the typeset page: the page is laid out again in the
 * light theme at print width, figures get stills at print resolution,
 * problems print as a hardcopy (with `options.answers`, plus an answer key),
 * and each PDF page is rasterised at about 200 dpi.
 */
export async function typesetPdf(
  engine: Engine,
  article: HTMLElement,
  options: PdfOptions,
  onProgress: (progress: PdfProgress) => void,
): Promise<Blob> {
  const host = printHost();
  try {
    const page = article.cloneNode(true) as HTMLElement;
    page.classList.add('tex-page-print');
    page.querySelectorAll('.tex-flash').forEach((e) => e.classList.remove('tex-flash'));
    host.append(page);
    await printProblems(engine, page, options);
    await printStills(engine, page, onProgress);
    await document.fonts.ready;

    const breaks = pageBreaks(page);
    const total = breaks.length - 1;
    const fontEmbedCSS = await getFontEmbedCSS(page);
    const pdf = new jsPDF({ unit: 'mm', format: 'a4', orientation: 'portrait', compress: true });
    for (let i = 0; i < total; i++) {
      onProgress({ phase: 'pages', done: i, total });
      const top = breaks[i];
      const height = Math.ceil(breaks[i + 1] - top);
      const canvas = await rasterise(page, top, height, fontEmbedCSS);
      if (i > 0) pdf.addPage('a4', 'portrait');
      pdf.addImage(canvas, 'PNG', paper.margin, paper.margin, textWidth, height / pxPerMm, undefined, 'FAST');
    }
    onProgress({ phase: 'pages', done: total, total });
    return pdf.output('blob');
  } finally {
    host.remove();
  }
}
