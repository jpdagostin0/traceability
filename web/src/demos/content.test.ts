// Every chapter folder under demos/ is complete and attributed, and the
// bundled catalogue lists exactly those folders.
import { existsSync, readdirSync, readFileSync, statSync } from 'node:fs';
import { join } from 'node:path';
import { afterAll, describe, expect, it } from 'vitest';
import seriesJson from '../../../demos/series.json';
import { chapters, chaptersOf, checkChapter, coverChapter, findChapter, series } from './catalog';
import { adaptedWordsPerSecond, maxWordsPerSecond, parseNarration } from '../narration/vtt';
import { chapterMeta, license, seriesList } from './types';
import { sourceAnchors, unplacedProblems } from '../latex/anchors';

const demos = join(import.meta.dirname, '../../../demos');

const folders = series.flatMap((s) => {
  const dir = join(demos, s.id);
  if (!existsSync(dir)) return [];
  return readdirSync(dir)
    .filter((name) => statSync(join(dir, name)).isDirectory())
    .map((slug) => ({ series: s.id, slug, dir: join(dir, slug) }));
});

/** Problems a chapter's text does not place yet: shown at its end, listed for the content authors. */
const unplaced: string[] = [];

afterAll(() => {
  if (unplaced.length > 0) console.warn(`Problems not placed in their chapter's text (shown at the end):\n  ${unplaced.join('\n  ')}`);
});

describe('demos', () => {
  it('has the licence, the readme and only known series folders', () => {
    expect(readFileSync(join(demos, 'LICENSE'), 'utf8')).toMatch(/^Attribution-NonCommercial-ShareAlike 4\.0 International/);
    expect(readFileSync(join(demos, 'README.md'), 'utf8')).toContain('3b1b/videos');
    const dirs = readdirSync(demos).filter((name) => statSync(join(demos, name)).isDirectory());
    expect(dirs.filter((d) => !series.some((s) => s.id === d))).toEqual([]);
    expect(series.map((s) => s.id)).toEqual(['linear-algebra', 'calculus', 'multivariable', 'differential-equations', 'engineering']);
  });

  it('lists every chapter folder', () => {
    expect(folders.length).toBeGreaterThan(0);
    expect(chapters.map((c) => `${c.series}/${c.slug}`).sort()).toEqual(folders.map((f) => `${f.series}/${f.slug}`).sort());
  });

  describe('series.json', () => {
    it('has unique ids', () => {
      expect(new Set(series.map((s) => s.id)).size).toBe(series.length);
    });

    for (const book of series) {
      it(`gives ${book.id} a landing page: chapters, an intro and a cover`, () => {
        expect(chaptersOf(book.id).length).toBeGreaterThan(0);
        // Two or three sentences, longer than the one-line card description.
        const sentences = book.intro.split(/(?<=[.!?])\s+/);
        expect(sentences.length).toBeGreaterThanOrEqual(2);
        expect(sentences.length).toBeLessThanOrEqual(3);
        expect(book.intro.length).toBeGreaterThan(book.description.length);
        if (book.cover) expect(findChapter(book.id, book.cover), `cover ${book.cover}`).not.toBeNull();
        expect(coverChapter(book)?.series).toBe(book.id);
      });
    }

    it('rejects a book without an intro or with a bad cover', () => {
      const [book] = seriesList.parse(seriesJson);
      expect(seriesList.safeParse([{ ...book, intro: undefined }]).success).toBe(false);
      expect(seriesList.safeParse([{ ...book, cover: 'Chapter 3' }]).success).toBe(false);
      expect(seriesList.safeParse([{ ...book, cover: undefined }]).success).toBe(true);
    });
  });

  it('rejects incomplete metadata', () => {
    const meta = JSON.parse(readFileSync(join(folders[0].dir, 'meta.json'), 'utf8'));
    const problem = (json: unknown, slug = folders[0].slug) => {
      const checked = checkChapter(folders[0].series, slug, json);
      return 'problem' in checked ? checked.problem : null;
    };
    expect(problem(meta)).toBeNull();
    expect(problem({ ...meta, sources: [] })).toMatch(/sources/);
    expect(problem({ ...meta, sources: undefined })).toMatch(/sources/);
    expect(problem({ ...meta, video: { title: 'x', url: 'https://example.com/' } })).toMatch(/video/);
    expect(problem({ ...meta, order: meta.order + 1 })).toMatch(/folder name/);
    expect(problem({ ...meta, series: 'calculus' })).toMatch(/series/);
  });

  for (const folder of folders) {
    describe(`${folder.series}/${folder.slug}`, () => {
      it('has valid metadata', () => {
        const checked = checkChapter(folder.series, folder.slug, JSON.parse(readFileSync(join(folder.dir, 'meta.json'), 'utf8')));
        expect('problem' in checked ? checked.problem : null).toBeNull();
      });

      it('has its text and scene, both attributed', () => {
        const adapted = Boolean(series.find((s) => s.id === folder.series)?.credit);
        for (const file of ['chapter.tex', 'scene.lua']) {
          const text = readFileSync(join(folder.dir, file), 'utf8');
          // The header comment travels with the files when the chapter is opened as a project.
          if (adapted) expect(text.slice(0, 600), file).toContain('3Blue1Brown');
          expect(text.slice(0, 600), file).toContain(license.name);
        }
        expect(readFileSync(join(folder.dir, 'chapter.tex'), 'utf8')).toContain('\\begin{document}');
      });

      it('has readable video anchors and no abstract', () => {
        const tex = readFileSync(join(folder.dir, 'chapter.tex'), 'utf8');
        // The reader follows the video; the card's summary comes from meta.json.
        expect(tex, 'chapter.tex').not.toContain('\\begin{abstract}');
        const anchors = sourceAnchors(tex);
        expect(anchors.filter((a) => a.spec === null).map((a) => `line ${a.line}: ${a.raw}`)).toEqual([]);
        // Times written as seconds must not go backwards (sections are checked against the scene by cargo test).
        const times = anchors.flatMap((a) => (a.spec?.time !== undefined ? [a.spec.time] : []));
        expect(times.filter((t, i) => i > 0 && t < times[i - 1])).toEqual([]);
        const problems = existsSync(join(folder.dir, 'problems')) ? readdirSync(join(folder.dir, 'problems')).map((f) => `problems/${f}`) : [];
        for (const name of unplacedProblems(tex, problems)) unplaced.push(`${folder.series}/${folder.slug}: ${name}`);
      });

      it('has a well-formed narration, if any', () => {
        const file = join(folder.dir, 'narration.vtt');
        if (!existsSync(file)) return;
        const meta = chapterMeta.parse(JSON.parse(readFileSync(join(folder.dir, 'meta.json'), 'utf8')));
        const rate = meta.narration === 'video' ? adaptedWordsPerSecond : maxWordsPerSecond;
        const { cues, problems } = parseNarration(readFileSync(file, 'utf8'), rate);
        expect(problems).toEqual([]);
        expect(cues.length).toBeGreaterThan(0);
      });

      it('has a unique order in its series', () => {
        const same = chapters.filter((c) => c.series === folder.series && c.slug.slice(0, 2) === folder.slug.slice(0, 2));
        expect(same).toHaveLength(1);
      });
    });
  }
});
