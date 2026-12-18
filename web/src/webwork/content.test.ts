// Every WeBWorK problem under demos/ runs in the supported subset with many
// seeds, its answers grade correct against themselves, and every
// `\pgproblem{name}` in a chapter has its `problems/<name>.pg`.
import { existsSync, readdirSync, readFileSync, statSync } from 'node:fs';
import { join, relative } from 'node:path';
import { describe, expect, it } from 'vitest';
import { renderTex } from '../latex/katex';
import { checkAnswer } from './check';
import type { Inline, Paragraph } from './pgml';
import { runProblem } from './problem';
import { valueTex, valueText } from './values';

const demos = join(import.meta.dirname, '../../../demos');

function walk(dir: string): string[] {
  return readdirSync(dir).flatMap((name) => {
    const path = join(dir, name);
    return statSync(path).isDirectory() ? walk(path) : [path];
  });
}

const files = walk(demos);
const problems = files.filter((f) => f.endsWith('.pg'));
const chapters = files.filter((f) => f.endsWith('chapter.tex'));

type Math = Extract<Inline, { type: 'math' }>;

/** Every piece of math in some paragraphs, substitutions done. */
function mathIn(paragraphs: Paragraph[]): Math[] {
  const walkInline = (nodes: Inline[]): Math[] =>
    nodes.flatMap((node) => (node.type === 'math' ? [node] : node.type === 'strong' || node.type === 'em' ? walkInline(node.children) : []));
  return paragraphs.flatMap((p) => walkInline(p.children));
}

describe('WeBWorK problems in demos/', () => {
  it('lives in problems/ folders of chapters', () => {
    expect(problems.length).toBeGreaterThan(0);
    for (const file of problems) expect(relative(demos, file)).toMatch(/^[^/]+\/\d{2}-[^/]+\/problems\/[a-z0-9-]+\.pg$/);
  });

  for (const file of problems) {
    it(`${relative(demos, file)} runs and accepts its own answers`, () => {
      const source = readFileSync(file, 'utf8');
      for (let seed = 1; seed <= 25; seed++) {
        const problem = runProblem(source, seed);
        expect(problem.hint, 'a hint').not.toBeNull();
        expect(problem.solution, 'a solution').not.toBeNull();
        for (const math of [problem.statement, problem.hint!, problem.solution!].flatMap(mathIn)) {
          expect(renderTex(math.tex, math.display).error, `seed ${seed}: ${math.tex}`).toBeUndefined();
        }
        for (const blank of problem.blanks) {
          const typed = valueText(blank.answer);
          expect(checkAnswer(blank.answer, typed), `seed ${seed}: ${typed}`).toEqual({ score: 1 });
          expect(renderTex(valueTex(blank.answer), false).error, `seed ${seed}: TeX of ${typed}`).toBeUndefined();
        }
      }
    });
  }

  for (const chapter of chapters) {
    const uses = [...readFileSync(chapter, 'utf8').matchAll(/\\pgproblem\{([^}]*)\}/g)].map((m) => m[1]);
    if (uses.length === 0) continue;
    it(`${relative(demos, chapter)} names existing problems`, () => {
      for (const name of uses) expect(existsSync(join(chapter, '..', 'problems', `${name}.pg`)), name).toBe(true);
    });
  }
});
