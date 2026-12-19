// The chapters under demos/ at the repository root, bundled by Vite: the
// metadata eagerly (it is small and the gallery needs all of it), each
// chapter's text, scene and files lazily as separate chunks.
import { z } from 'zod';
import seriesJson from '../../../demos/series.json';
import { chapterMeta, seriesList, slugPattern, type Chapter, type ChapterContent, type ChapterMeta, type Series } from './types';

const root = '../../../demos/';

const metas = import.meta.glob<unknown>('../../../demos/*/*/meta.json', { eager: true, import: 'default' });

// Images load as URLs (Vite wants literal patterns, so the extensions repeat); everything else is text.
const texts = import.meta.glob<string>(['../../../demos/*/*/**/*', '!**/meta.json', '!**/*.{png,jpg,jpeg,gif,webp,avif,svg}'], {
  query: '?raw',
  import: 'default',
});
// Only the paths: which chapters are narrated (the text loads with the chapter).
const narrations = new Set(Object.keys(import.meta.glob('../../../demos/*/*/narration.vtt')));

const assets = import.meta.glob<string>('../../../demos/*/*/**/*.{png,jpg,jpeg,gif,webp,avif,svg}', {
  query: '?url',
  import: 'default',
});

/** The series in order. */
export const series: Series[] = seriesList.parse(seriesJson);

/** The checked metadata of the chapter in `demos/<seriesId>/<slug>`, or why it cannot be listed. */
export function checkChapter(seriesId: string, slug: string, json: unknown): { meta: ChapterMeta } | { problem: string } {
  const parsed = chapterMeta.safeParse(json);
  if (!parsed.success) return { problem: `meta.json: ${z.prettifyError(parsed.error)}` };
  const meta = parsed.data;
  if (meta.series !== seriesId) return { problem: `meta.json names the series ${meta.series}` };
  const book = series.find((s) => s.id === seriesId);
  if (!book) return { problem: `the series ${seriesId} is not in series.json` };
  if (book.credit && (!meta.sources || !meta.video)) return { problem: 'meta.json: an adapted chapter needs its sources and video' };
  if (!book.credit && (meta.sources || meta.video)) return { problem: 'meta.json: sources and video belong to adapted books (with a credit)' };
  if (Number(slugPattern.exec(slug)?.[1]) !== meta.order) {
    return { problem: 'the folder name must be the two-digit order, a dash and a slug' };
  }
  return { meta };
}

const seriesIndex = (id: string) => series.findIndex((s) => s.id === id);

function readChapters(): Chapter[] {
  const chapters = Object.entries(metas).flatMap(([path, json]) => {
    const [seriesId, slug] = path.slice(root.length).split('/');
    const checked = checkChapter(seriesId, slug, json);
    if ('problem' in checked) {
      // One broken chapter must not take the gallery down; `npm test` fails on it.
      console.error(`demos/${seriesId}/${slug}: ${checked.problem}`);
      return [];
    }
    const narrated = narrations.has(`${root}${seriesId}/${slug}/narration.vtt`);
    return [{ series: seriesId, slug, meta: checked.meta, narrated }];
  });
  return chapters.sort((a, b) => seriesIndex(a.series) - seriesIndex(b.series) || a.meta.order - b.meta.order);
}

/** Every chapter, by series order then chapter order. */
export const chapters: Chapter[] = readChapters();

/** The chapter in `demos/<seriesId>/<slug>`, if there is one. */
export function findChapter(seriesId: string, slug: string): Chapter | null {
  return chapters.find((c) => c.series === seriesId && c.slug === slug) ?? null;
}

/** The series (book) `id`, if there is one. */
export function findSeries(id: string): Series | null {
  return series.find((s) => s.id === id) ?? null;
}

/** The chapters of the series `id`, in order. */
export function chaptersOf(id: string): Chapter[] {
  return chapters.filter((c) => c.series === id);
}

/** The chapter whose thumbnail is the book's cover: `cover`, else its first chapter. */
export function coverChapter(book: Series): Chapter | null {
  const inBook = chaptersOf(book.id);
  return inBook.find((c) => c.slug === book.cover) ?? inBook[0] ?? null;
}

/** The chapters before and after `chapter` in reading order, across series. */
export function neighbours(chapter: Chapter): { previous: Chapter | null; next: Chapter | null } {
  const index = chapters.indexOf(chapter);
  return { previous: chapters[index - 1] ?? null, next: chapters[index + 1] ?? null };
}

/** `<series>/<slug>`: a stable id for caches and the engine lease. */
export const chapterId = (chapter: Chapter) => `${chapter.series}/${chapter.slug}`;

async function fetchContent(chapter: Chapter): Promise<ChapterContent> {
  const folder = `${root}${chapterId(chapter)}/`;
  const inFolder = <T>(modules: Record<string, () => Promise<T>>) =>
    Object.entries(modules)
      .filter(([path]) => path.startsWith(folder))
      .map(([path, load]) => ({ path: path.slice(folder.length), load }));
  const [textFiles, imageFiles] = await Promise.all([
    Promise.all(inFolder(texts).map(async ({ path, load }) => ({ path, text: await load() }))),
    Promise.all(
      inFolder(assets).map(async ({ path, load }) => {
        const url = await load();
        return { path, url, data: new Uint8Array(await (await fetch(url)).arrayBuffer()) };
      }),
    ),
  ]);
  const tex = textFiles.find((f) => f.path === 'chapter.tex')?.text;
  const lua = textFiles.find((f) => f.path === 'scene.lua')?.text;
  if (tex === undefined || lua === undefined) throw new Error(`demos/${chapterId(chapter)} needs chapter.tex and scene.lua`);
  const encoder = new TextEncoder();
  const files = [
    ...textFiles.filter((f) => f.path !== 'chapter.tex' && f.path !== 'scene.lua').map((f) => ({ path: f.path, data: encoder.encode(f.text) })),
    ...imageFiles.map(({ path, data }) => ({ path, data })),
  ].sort((a, b) => a.path.localeCompare(b.path));
  return { tex, lua, files, images: new Map(imageFiles.map(({ path, url }) => [path, url])) };
}

const loaded = new Map<string, Promise<ChapterContent>>();

/** The chapter's text, scene and files; fetched once per page. */
export function loadChapter(chapter: Chapter): Promise<ChapterContent> {
  const id = chapterId(chapter);
  let content = loaded.get(id);
  if (!content) {
    content = fetchContent(chapter);
    // A failed fetch (offline) may be retried.
    content.catch(() => loaded.delete(id));
    loaded.set(id, content);
  }
  return content;
}
