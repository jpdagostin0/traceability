import { describe, expect, it } from 'vitest';
import type { Element, Root, RootContent } from 'hast';
import { latexToHast } from './document';
import { renderTex } from './katex';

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

  it('sets theorem-like blocks numbered per section with notes, labels and a QED mark', () => {
    const tree = latexToHast(
      '\\newtheorem{theorem}{Theorem}[section]\n\\section{A}\n\\begin{definition}[Derivative]\\label{def:d}\nText.\\end{definition}\n\\begin{theorem}\nBody.\\end{theorem}\n\\section{B}\n\\begin{example}\nEx.\\end{example}\n\\begin{proof}\nDone.\\end{proof}\n\\begin{proof}[Proof of the claim]\nAlso.\\end{proof}\n\\begin{remark}R.\\end{remark}\nSee \\ref{def:d}.',
    );
    const blocks = elements(tree).filter((e) => (e.properties.className as string[] | undefined)?.includes('tex-thm'));
    const textOf = (e: Root | RootContent): string =>
      e.type === 'text' ? e.value : 'children' in e ? e.children.map(textOf).join('') : '';
    const heads = blocks.map((b) => textOf(elements(b).find((e) => (e.properties.className as string[] | undefined)?.includes('tex-thm-head'))!));
    expect(heads).toEqual(['Definition 1.1 (Derivative).', 'Theorem 1.2.', 'Example 2.1.', 'Proof.', 'Proof of the claim.', 'Remark.']);
    expect(blocks.map((b) => (b.properties.className as string[])[1])).toEqual([
      'tex-thm-definition',
      'tex-thm-theorem',
      'tex-thm-example',
      'tex-thm-proof',
      'tex-thm-proof',
      'tex-thm-remark',
    ]);
    // The head opens the first paragraph; the proof ends with its mark.
    expect(blocks[0].children[0].type === 'element' && blocks[0].children[0].tagName).toBe('p');
    expect(textOf(blocks[0])).toContain('Definition 1.1 (Derivative). Text.');
    expect(textOf(blocks[3]).trim().endsWith('∎')).toBe(true);
    const ref = elements(tree).find((e) => e.tagName === 'a' && e.properties.href === `#${blocks[0].properties.id}`);
    expect(ref && textOf(ref)).toBe('1.1');
    expect(textOf(tree)).not.toContain('newtheorem');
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
  it('reads digit arguments inside matrices as TeX does (\\frac12 & 0)', () => {
    const tree = latexToHast(
      '$\\begin{bmatrix} 0 & \\frac12 & 0 \\\\ \\sqrt2 & 0 & \\frac 1 3 \\end{bmatrix}$ and\n\\begin{equation*}\\begin{pmatrix} \\frac12 & 1 \\end{pmatrix}\\end{equation*}',
    );
    const math = elements(tree).map((e) => {
      const tex = e.properties.dataTex;
      if (typeof tex === 'string') return tex;
      const inline = (e.properties.className as string[] | undefined)?.includes('inline-math');
      return inline ? e.children.map((c) => (c.type === 'text' ? c.value : '')).join('') : null;
    }).filter((t): t is string => t !== null);
    expect(math).toHaveLength(2);
    expect(math[0]).toContain('\\frac{1}{2}&0');
    expect(math[0]).toContain('\\sqrt{2}');
    expect(math[1]).toContain('\\frac{1}{2}');
    for (const tex of math) expect(renderTex(tex, true).error).toBeUndefined();
  });
});
