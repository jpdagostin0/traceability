// Video-linked anchors: `\at{<seconds>}` and `\atsection{<name>}` tie the
// passage they start to a moment of the scene (ERD section 11, "Following the
// video"). The typesetter turns each into a time chip; the Textbooks reader
// collects the chips in document order to scroll the text with the scene.
import type { TimelineSection } from '../engine/types';

/**
 * What an anchor names: a scene time in seconds, or a timeline section; a
 * name several sections share picks one by `occurrence` (1-based, default 1:
 * `\atsection[2]{name}` is the second section called `name`).
 */
export type AnchorSpec =
  | { time: number; section?: undefined; occurrence?: undefined }
  | { section: string; occurrence?: number; time?: undefined };

/** Data attributes the chip carries, read back by the reader. */
export const anchorTimeAttr = 'data-at-time';
export const anchorSectionAttr = 'data-at-section';
export const anchorOccurrenceAttr = 'data-at-occurrence';

/** The anchor `\at{arg}` writes, or null when the argument is not a number of seconds >= 0. */
export function timeAnchor(arg: string): AnchorSpec | null {
  const trimmed = arg.trim();
  if (!/^\d+(\.\d+)?$|^\.\d+$/.test(trimmed)) return null;
  return { time: Number(trimmed) };
}

/** Section names compare by their words, ignoring case and spacing. */
export function sameSection(a: string, b: string): boolean {
  const norm = (s: string) => s.trim().replace(/\s+/g, ' ').toLowerCase();
  return norm(a) === norm(b);
}

/** The anchor `\atsection[occurrence]{name}` writes, or null without a name or with a bad count. */
export function sectionAnchor(name: string, occurrence: string | null = null): AnchorSpec | null {
  const section = name.trim();
  if (!section) return null;
  const n = occurrence?.trim() ?? '';
  if (n === '') return { section };
  return /^[1-9]\d*$/.test(n) ? { section, occurrence: Number(n) } : null;
}

/** The anchor's scene time: its seconds, or its section's start; null for an unknown section. */
export function anchorTime(spec: AnchorSpec, sections: readonly TimelineSection[]): number | null {
  if (spec.time !== undefined) return spec.time;
  const named = sections.filter((s) => sameSection(s.name, spec.section));
  return named[(spec.occurrence ?? 1) - 1]?.time ?? null;
}

/** `m:ss` (or `h:mm:ss`) for a chip. */
export function clock(seconds: number): string {
  const whole = Math.max(0, Math.floor(seconds + 1e-6));
  const s = whole % 60;
  const m = Math.floor(whole / 60) % 60;
  const h = Math.floor(whole / 3600);
  const ss = String(s).padStart(2, '0');
  return h > 0 ? `${h}:${String(m).padStart(2, '0')}:${ss}` : `${m}:${ss}`;
}

/** An anchor written in a chapter's source, for checks without typesetting. */
export interface SourceAnchor {
  spec: AnchorSpec | null;
  /** The macro as written, for messages. */
  raw: string;
  /** 1-based line. */
  line: number;
}

/** The source without `%` comments (an escaped `\%` stays). */
export function stripComments(source: string): string {
  return source.replace(/(^|[^\\])%.*$/gm, '$1');
}

/** Every `\at{...}` and `\atsection[n]{...}` in `source`, in order. */
export function sourceAnchors(source: string): SourceAnchor[] {
  const text = stripComments(source);
  const anchors: SourceAnchor[] = [];
  for (const match of text.matchAll(/\\(at|atsection)\s*(?:\[([^\]]*)\])?\s*\{([^}]*)\}/g)) {
    const line = text.slice(0, match.index).split('\n').length;
    const spec = match[1] === 'at' ? timeAnchor(match[3]) : sectionAnchor(match[3], match[2] ?? null);
    anchors.push({ spec, raw: match[0], line });
  }
  return anchors;
}

/** Every `\pgproblem{name}` in `source`, in order. */
export function placedProblems(source: string): string[] {
  return [...stripComments(source).matchAll(/\\pgproblem\s*\{([^}]*)\}/g)].map((m) => m[1].trim());
}

/** Problem names (from `problems/<name>.pg` paths) that `source` does not place. */
export function unplacedProblems(source: string, paths: readonly string[]): string[] {
  const placed = new Set(placedProblems(source));
  return paths
    .map((p) => /^problems\/([^/]+)\.pg$/.exec(p)?.[1])
    .filter((name): name is string => name !== undefined && !placed.has(name))
    .sort();
}

/**
 * `source` with the problems it does not place appended at the end, under
 * "More exercises", so no problem in the folder goes unseen.
 */
export function withUnplacedProblems(source: string, paths: readonly string[]): string {
  const missing = unplacedProblems(source, paths);
  if (missing.length === 0) return source;
  const block = `\n\\section*{More exercises}\n${missing.map((name) => `\\pgproblem{${name}}`).join('\n')}\n`;
  const end = source.lastIndexOf('\\end{document}');
  return end < 0 ? source + block : source.slice(0, end) + block + source.slice(end);
}
