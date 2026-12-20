// Reads the typeset chapter's layout for following the video: its passages
// (from the time chips, else the figures) and the questions in them.
import type { TimelineSection } from '../engine/types';
import { anchorTime, type AnchorSpec } from '../latex/anchors';
import { monotonic, passageRanges, questionStop, type Passage } from './follow';

export interface Layout {
  passages: (Passage & { start: number; end: number })[];
  /** The page's top-level blocks. */
  blocks: Element[];
  /** Questions with the time their passage ends (where "Pause at questions" stops). */
  questions: { block: Element; stop: number }[];
  /** Where the highlight rule goes, in the pane's coordinates. */
  ruleLeft: number;
}

const headings = new Set(['H2', 'H3', 'H4', 'H5', 'H6']);

/** `\section`, `\subsection`, `\subsubsection` (not `\paragraph`): where uncovered text can start. */
const sectionHeadings = new Set(['H2', 'H3', 'H4']);

/** The top-level block of `page` holding `node`. */
function blockOf(page: Element, node: Element): Element | null {
  let current: Element | null = node;
  while (current && current.parentElement !== page) current = current.parentElement;
  return current;
}

function chipSpec(chip: Element): AnchorSpec | null {
  const time = chip.getAttribute('data-at-time');
  if (time !== null && time !== '') return { time: Number(time) };
  const section = chip.getAttribute('data-at-section');
  const occurrence = chip.getAttribute('data-at-occurrence');
  return section ? { section, occurrence: occurrence ? Number(occurrence) : undefined } : null;
}

function figureTime(box: Element): number | null {
  try {
    const time = (JSON.parse(box.getAttribute('data-view') ?? 'null') as { time?: number } | null)?.time;
    return typeof time === 'number' ? time : null;
  } catch {
    return null;
  }
}

/**
 * The passages of the chapter in `pane`: each explicit anchor (`\at`,
 * `\atsection`) starts one at its block (or at the heading just above it)
 * and it runs to the next anchor or to the next heading without one;
 * a chapter without anchors falls back to its figures' times.
 */
export function readLayout(pane: HTMLElement, sections: readonly TimelineSection[]): Layout | null {
  const page = pane.querySelector('.tex-page');
  if (!page) return null;
  const blocks = Array.from(page.children);
  const chips = Array.from(page.querySelectorAll('.tex-at'));
  const sources =
    chips.length > 0
      ? chips.map((chip) => {
          const spec = chipSpec(chip);
          return { node: chip, time: spec ? anchorTime(spec, sections) : null };
        })
      : Array.from(page.querySelectorAll('.tex-pview-box')).map((box) => ({ node: box, time: figureTime(box) }));

  const starts: { start: number; time: number }[] = [];
  for (const anchor of monotonic(sources)) {
    const block = blockOf(page, anchor.node);
    let start = block ? blocks.indexOf(block) : -1;
    if (start < 0) continue;
    const previous = blocks[start - 1];
    if (previous && headings.has(previous.tagName) && !previous.querySelector('.tex-at')) start--;
    if (starts.length > 0 && start <= starts[starts.length - 1].start) continue;
    starts.push({ start, time: anchor.time });
  }

  const paneTop = pane.getBoundingClientRect().top - pane.scrollTop;
  const top = (el: Element) => el.getBoundingClientRect().top - paneTop;
  const bottom = (el: Element) => el.getBoundingClientRect().bottom - paneTop;
  // Section headings without an anchor start text the video does not cover.
  const breaks = blocks.flatMap((block, index) =>
    sectionHeadings.has(block.tagName) && !block.querySelector('.tex-at') && !starts.some((s) => s.start === index) ? [index] : [],
  );
  const passages = passageRanges(starts, breaks, blocks.length).map(({ start, end, time }) => ({
    time,
    start,
    end,
    top: top(blocks[start]),
    bottom: bottom(blocks[end - 1]),
  }));

  const questions: Layout['questions'] = [];
  blocks.forEach((block, index) => {
    if (!block.matches('.pg-problem, .tex-exercise, .tex-pgproblem') && !block.querySelector('.pg-problem')) return;
    const stop = questionStop(passages, index);
    if (stop !== null) questions.push({ block, stop });
  });

  const pageRect = page.getBoundingClientRect();
  const padding = parseFloat(getComputedStyle(page).paddingLeft) || 0;
  const ruleLeft = pageRect.left - pane.getBoundingClientRect().left + Math.max(padding / 2, 4);
  return { passages, blocks, questions, ruleLeft };
}
