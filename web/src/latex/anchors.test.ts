import { describe, expect, it } from 'vitest';
import type { Element, Root, RootContent } from 'hast';
import { anchorTime, clock, placedProblems, sourceAnchors, timeAnchor, unplacedProblems, withUnplacedProblems } from './anchors';
import { latexToHast } from './document';

function elements(node: Root | RootContent): Element[] {
  const own = node.type === 'element' ? [node] : [];
  const children = 'children' in node ? node.children.flatMap(elements) : [];
  return [...own, ...children];
}

const sections = [
  { time: 0, name: 'Opening quote' },
  { time: 95.5, name: 'The area of a circle' },
];

describe('anchors', () => {
  it('reads times and resolves sections', () => {
    expect(timeAnchor(' 12.5 ')).toEqual({ time: 12.5 });
    expect(timeAnchor('-3')).toBeNull();
    expect(timeAnchor('1:20')).toBeNull();
    expect(anchorTime({ time: 7 }, sections)).toBe(7);
    expect(anchorTime({ section: 'the  area of a Circle' }, sections)).toBe(95.5);
    expect(anchorTime({ section: 'Nope' }, sections)).toBeNull();
  });

  it('picks a repeated section name by its occurrence', () => {
    const repeated = [...sections, { time: 120, name: 'Opening Quote' }];
    expect(anchorTime({ section: 'Opening quote' }, repeated)).toBe(0);
    expect(anchorTime({ section: 'Opening quote', occurrence: 2 }, repeated)).toBe(120);
    expect(anchorTime({ section: 'Opening quote', occurrence: 3 }, repeated)).toBeNull();
    expect(sourceAnchors('\\atsection[2]{Opening quote} \\atsection[0]{x} \\atsection[]{y}').map((a) => a.spec)).toEqual([
      { section: 'Opening quote', occurrence: 2 },
      null,
      { section: 'y' },
    ]);
    const tree = latexToHast('Text \\atsection[2]{Opening quote} here.');
    const chip = elements(tree).find((e) => e.properties.dataAtRaw !== undefined)!;
    expect([chip.properties.dataAtSection, chip.properties.dataAtOccurrence, chip.properties.dataAtRaw]).toEqual([
      'Opening quote',
      '2',
      '\\atsection[2]{Opening quote}',
    ]);
  });

  it('formats chip times', () => {
    expect(clock(0)).toBe('0:00');
    expect(clock(95.5)).toBe('1:35');
    expect(clock(3725)).toBe('1:02:05');
  });

  it('lists anchors in the source, skipping comments', () => {
    const anchors = sourceAnchors('\\at{3}\n% \\at{99}\nText \\atsection{The area of a circle} and \\at{x}.');
    expect(anchors.map((a) => [a.spec, a.line])).toEqual([
      [{ time: 3 }, 1],
      [{ section: 'The area of a circle' }, 3],
      [null, 3],
    ]);
  });

  it('typesets anchors as chips, hoisting one written after a heading into it', () => {
    const tree = latexToHast('\\section{Rings}\\label{sec:r}\n\\atsection{One ring}\n\nText \\at{12.5} here.\n\nMore.');
    const chips = elements(tree).filter((e) => e.properties.dataAtRaw !== undefined);
    expect(chips.map((c) => [c.properties.dataAtTime, c.properties.dataAtSection])).toEqual([
      [undefined, 'One ring'],
      ['12.5', undefined],
    ]);
    const heading = elements(tree).find((e) => e.tagName === 'h2')!;
    expect(elements(heading).some((e) => e.properties.dataAtSection === 'One ring')).toBe(true);
    // No empty paragraph is left where the anchor was.
    const paragraphs = elements(tree).filter((e) => e.tagName === 'p');
    expect(paragraphs.filter((p) => p.children.length === 0)).toEqual([]);
  });
});

describe('inline questions', () => {
  it('numbers exercises together with problems and collapses hints', () => {
    const tree = latexToHast(
      '\\pgproblem{a}\n\\begin{exercise}\nWhy?\n\\begin{hint}Look.\\end{hint}\n\\begin{solution}Because.\\end{solution}\n\\end{exercise}\n\\pgproblem{b}',
    );
    const numbered = elements(tree)
      .filter((e) => e.properties.dataPgproblem !== undefined || e.properties.dataExercise !== undefined)
      .map((e) => e.properties.dataNumber ?? e.properties.dataExercise);
    expect(numbered).toEqual(['1', '2', '3']);
    const details = elements(tree).filter((e) => e.tagName === 'details');
    expect(details.map((d) => d.properties.className)).toEqual([['tex-exercise-hint'], ['tex-exercise-solution']]);
    expect(elements(tree).some((e) => e.tagName === 'p' && elements(e).some((c) => c.tagName === 'details'))).toBe(false);
  });

  it('appends the problems a chapter does not place', () => {
    const tex = '\\begin{document}\nText. \\pgproblem{ring-sum}\n% \\pgproblem{commented}\n\\end{document}';
    const paths = ['problems/ring-sum.pg', 'problems/outer.pg', 'problems/commented.pg', 'scene.lua'];
    expect(placedProblems(tex)).toEqual(['ring-sum']);
    expect(unplacedProblems(tex, paths)).toEqual(['commented', 'outer']);
    const full = withUnplacedProblems(tex, paths);
    expect(full).toMatch(/\\section\*\{More exercises\}\n\\pgproblem\{commented\}\n\\pgproblem\{outer\}\n\n?\\end\{document\}$/);
    expect(withUnplacedProblems(tex, ['problems/ring-sum.pg'])).toBe(tex);
  });
});
