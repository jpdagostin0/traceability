import { z } from 'zod';

const text = z.string().trim().min(1);
const number = z.number().refine(Number.isFinite, 'must be a finite number');
const link = (prefix: string) => z.string().startsWith(prefix);

const cameraPose = z.object({
  focus: z.tuple([number, number, number]).default([0, 0, 0]),
  yaw: number,
  pitch: number,
  radius: number.refine((r) => r > 0, 'must be positive'),
});

/** How much a chapter assumes. */
export const levels = ['introductory', 'intermediate', 'advanced'] as const;
export type Level = (typeof levels)[number];

/** The schema of a chapter's `meta.json` (demos/README.md). */
export const chapterMeta = z.object({
  title: text,
  series: text,
  order: z.int().nonnegative(),
  /** One or two sentences for the gallery card. */
  summary: text,
  /** One sentence describing what the scene shows: the render's text alternative for screen readers. */
  description: text.max(240),
  level: z.enum(levels),
  /** The 3b1b/videos files the chapter adapts; required in books with a `credit`, absent in original ones. */
  sources: z.array(z.object({ file: text, url: link('https://github.com/3b1b/videos/') })).min(1).optional(),
  /** The 3Blue1Brown video the chapter follows; required in books with a `credit`, absent in original ones. */
  video: z.object({ title: text, url: link('https://www.youtube.com/') }).optional(),
  /** The moment the gallery card shows; without a camera the scene's keyframes decide. */
  thumbnail: z.object({ time: number.refine((t) => t >= 0, 'must not be negative'), camera: cameraPose.optional() }),
  draft: z.boolean().optional(),
  /**
   * `"video"`: `narration.vtt` is the adapted video's own words (its captions
   * retimed onto the scene), which may run at up to 4.5 words per second.
   */
  narration: z.literal('video').optional(),
});
export type ChapterMeta = z.infer<typeof chapterMeta>;

/** Chapter folder names: two digits (the order), a dash, a lowercase slug. */
export const slugPattern = /^(\d{2})-[a-z0-9]+(?:-[a-z0-9]+)*$/;

/** The schema of `demos/series.json`: the series (the books), in order. */
export const seriesList = z.array(
  z.object({
    id: text,
    title: text,
    /** One line for the book's card on the textbooks home. */
    description: text,
    /** Two or three sentences for the book's landing page. */
    intro: text,
    /** What the book adapts, completing "Adapted from …, by Grant Sanderson"; absent for a book written for Traceability. */
    credit: text.optional(),
    /** The folder of the chapter whose thumbnail is the book's cover; the first chapter's without it. */
    cover: z.string().regex(slugPattern).optional(),
    /** The YouTube playlist the series follows. */
    playlist: link('https://www.youtube.com/').optional(),
  }),
);
export type Series = z.infer<typeof seriesList>[number];

/** Where an adapted chapter comes from; null for a chapter written for Traceability. */
export function adaptation(meta: ChapterMeta): { sources: NonNullable<ChapterMeta['sources']>; video: NonNullable<ChapterMeta['video']> } | null {
  return meta.sources && meta.video ? { sources: meta.sources, video: meta.video } : null;
}

/** A chapter in the catalogue: its metadata and where it lives. */
export interface Chapter {
  series: string;
  /** The folder name, `<nn>-<slug>`. */
  slug: string;
  meta: ChapterMeta;
  /** Whether the folder has a `narration.vtt`: the scene is voiced and subtitled. */
  narrated: boolean;
}

/** What a chapter's folder holds besides `meta.json`. */
export interface ChapterContent {
  tex: string;
  lua: string;
  /** Every other file, by path relative to the folder, as a project file. */
  files: { path: string; data: Uint8Array }[];
  /** URLs of the image files, by the same paths, for `\includegraphics`. */
  images: Map<string, string>;
}

/** The licence of every chapter, as named in the attribution. */
export const license = { name: 'CC BY-NC-SA 4.0', url: 'https://creativecommons.org/licenses/by-nc-sa/4.0/' };
