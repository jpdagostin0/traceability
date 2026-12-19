import { describe, expect, it } from 'vitest';
import type { Element, Root, RootContent } from 'hast';
import { latexToHast } from './document';

/** Every element of the tree, depth first. */
function elements(node: Root | RootContent): Element[] {
  const own = node.type === 'element' ? [node] : [];
  const children = 'children' in node ? node.children.flatMap(elements) : [];
  return [...own, ...children];
}

describe('latexToHast', () => {
  it('sets \\paragraph and \\subparagraph as small headings', () => {
    const headings = elements(latexToHast('\\paragraph{Why.} Text.\n\n\\subparagraph{Note} More.'))
      .filter((e) => e.tagName === 'h6')
      .map((e) => [e.properties.className, e.children.map((c) => (c.type === 'text' ? c.value : '')).join('')]);
    expect(headings).toEqual([
      [['section-paragraph'], 'Why.'],
      [['section-subparagraph'], 'Note'],
    ]);
  });

  it('numbers \\pgproblem placeholders in document order, outside paragraphs', () => {
    const tree = latexToHast('\\section*{Exercises}\nText.\n\\pgproblem{first}\n\\pgproblem{second-one}\n\nMore.');
    const problems = elements(tree).filter((e) => e.properties.dataPgproblem !== undefined);
    expect(problems.map((e) => [e.tagName, e.properties.dataPgproblem, e.properties.dataNumber])).toEqual([
      ['div', 'first', '1'],
      ['div', 'second-one', '2'],
    ]);
    const paragraphs = elements(tree).filter((e) => e.tagName === 'p');
    expect(paragraphs.some((p) => elements(p).some((e) => e.properties.dataPgproblem !== undefined))).toBe(false);
  });

  it('sets tabular with rules, alignment and \\multicolumn', () => {
    const tree = latexToHast(
      '\\begin{tabular}{|r|lc}\\toprule Qty & Part & Mass\\\\ \\midrule 4 & Motor & $31.5$\\\\ \\multicolumn{2}{r}{Total} & 126\\\\ \\bottomrule\\end{tabular}',
    );
    const rows = elements(tree).filter((e) => e.tagName === 'tr');
    expect(rows.map((r) => r.properties.className ?? [])).toEqual([['tex-rule-heavy'], ['tex-rule'], ['tex-rule-heavy-below']]);
    const cells = rows.map((r) => r.children.filter((c): c is Element => c.type === 'element'));
    expect(cells.map((r) => r.length)).toEqual([3, 3, 2]);
    expect(cells[0][0].properties.style).toBe('text-align: right; border-left: 1px solid; border-right: 1px solid');
    expect(cells[0][2].properties.style).toBe('text-align: center');
    expect(cells[2][0].properties).toMatchObject({ colSpan: '2', style: 'text-align: right' });
    expect(elements(cells[1][2]).some((e) => (e.properties.className as string[] | undefined)?.includes('inline-math'))).toBe(true);
  });

  it('numbers captioned tables apart from figures', () => {
    const tree = latexToHast(
      '\\begin{figure}\\caption{A}\\end{figure}\\begin{table}\\caption{Parts}\\label{tab:bom}\\begin{tabular}{l}x\\end{tabular}\\end{table}See \\ref{tab:bom}.',
    );
    const labels = elements(tree)
      .filter((e) => (e.properties.className as string[] | undefined)?.includes('tex-caption-label'))
      .map((e) => e.children.map((c) => (c.type === 'text' ? c.value : '')).join(''));
    expect(labels).toEqual(['Figure 1.', 'Table 1.']);
    const table = elements(tree).find((e) => e.properties.id === 'tex-tab-1');
    expect(table?.properties.className).toEqual(['tex-figure', 'tex-table']);
    const ref = elements(tree).find((e) => e.tagName === 'a' && e.properties.href === '#tex-tab-1');
    expect(ref).toBeDefined();
  });
});
