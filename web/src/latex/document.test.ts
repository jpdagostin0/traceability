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
});
