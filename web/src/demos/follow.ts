// The Textbooks reader scrolls its text with the scene: pure mapping from a
// scene time to a scroll position, over the passages the time chips start
// (ERD section 11, "Following the video").

/** A passage of the text: from its anchor's block to the next anchor's, in scroll coordinates. */
export interface Passage {
  /** Scene time the passage starts at. */
  time: number;
  top: number;
  bottom: number;
}

/** The passage playing at `time`: the last one starting at or before it, or -1 before the first. */
export function passageIndex(passages: readonly { time: number }[], time: number): number {
  let found = -1;
  for (let i = 0; i < passages.length; i++) {
    if (passages[i].time <= time + 1e-6) found = i;
    else break;
  }
  return found;
}

export interface FollowGeometry {
  /** Height of the scrolling pane. */
  viewport: number;
  /** What covers the pane's top (the sticky head bar). */
  inset: number;
  /** Largest scrollTop. */
  max: number;
}

/** Room left above a passage's top when it comes into view, as a fraction of the visible height. */
export const lead = 0.12;

/**
 * Where the pane should scroll for `time`: the current passage's top just
 * below the head; a passage taller than the pane scrolls through in step
 * with the scene until the next passage starts (`end` for the last one).
 */
export function followTarget(passages: readonly Passage[], time: number, end: number, geometry: FollowGeometry): number {
  const i = passageIndex(passages, time);
  if (i < 0) return 0;
  const passage = passages[i];
  const visible = Math.max(1, geometry.viewport - geometry.inset);
  const next = passages[i + 1]?.time ?? end;
  const span = next - passage.time;
  const progress = span > 0 ? Math.min(Math.max((time - passage.time) / span, 0), 1) : 0;
  const overflow = Math.max(0, passage.bottom - passage.top - visible * (1 - 2 * lead));
  const target = passage.top - geometry.inset - visible * lead + progress * overflow;
  return Math.round(Math.min(Math.max(target, 0), Math.max(geometry.max, 0)));
}

/**
 * Where each passage ends: at the next passage's start, or earlier at a
 * heading that starts no passage (`breaks`, block indices). A chapter's
 * text goes beyond the video (proofs, extra examples, exercise sets) under
 * headings without an anchor; those blocks belong to no passage, so the
 * text skips them while following and the highlight never covers them.
 */
export function passageRanges<T extends { start: number }>(
  starts: readonly T[],
  breaks: readonly number[],
  total: number,
): (T & { end: number })[] {
  return starts.map((passage, i) => {
    const next = starts[i + 1]?.start ?? total;
    const cut = breaks.find((b) => b > passage.start && b < next);
    return { ...passage, end: cut ?? next };
  });
}

/**
 * The time "Pause at questions" stops for a question in block `index`: when
 * the next passage after it starts, so a question inside a passage or in
 * the uncovered text after it waits until the video moves on. Null before
 * the first passage and after the last.
 */
export function questionStop(passages: readonly { start: number; time: number }[], index: number): number | null {
  if (passages.length === 0 || index < passages[0].start) return null;
  return passages.find((p) => p.start > index)?.time ?? null;
}

/**
 * Times sorted for following: anchors whose time is unknown are dropped,
 * and an anchor earlier than the one before it (a recap pointing back) is
 * dropped too, so the mapping stays monotonic.
 */
export function monotonic<T extends { time: number | null }>(anchors: readonly T[]): (T & { time: number })[] {
  const kept: (T & { time: number })[] = [];
  for (const anchor of anchors) {
    if (anchor.time === null) continue;
    const last = kept[kept.length - 1];
    if (last && anchor.time < last.time) continue;
    kept.push(anchor as T & { time: number });
  }
  return kept;
}

/**
 * The question the playhead just reached, if any: `stops` are the times
 * where a question's passage ends. Only small forward steps count (playing),
 * not seeks.
 */
export function reachedStop(stops: readonly number[], from: number, to: number, maxStep = 1): number | null {
  if (!(to > from) || to - from > maxStep) return null;
  return stops.find((stop) => stop > from + 1e-6 && stop <= to + 1e-6) ?? null;
}

/** Whether scrolling from `current` to `target` is worth doing (avoids constant tiny moves). */
export function shouldScroll(current: number, target: number, threshold = 24): boolean {
  return Math.abs(current - target) >= threshold;
}
