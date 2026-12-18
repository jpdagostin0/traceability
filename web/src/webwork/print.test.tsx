import { renderToStaticMarkup } from 'react-dom/server';
import { describe, expect, it } from 'vitest';
import { renderTex } from '../latex/katex';
import { AnswerKey, PrintProblem } from './print';
import { runProblem } from './problem';
import { valueTex } from './values';

const pg = (body: string) =>
  `DOCUMENT();\nloadMacros('PGstandard.pl', 'PGML.pl', 'MathObjects.pl');\n${body}\nENDDOCUMENT();\n`;

const twoBlanks = runProblem(
  pg(`Context('Matrix');
$A = Matrix([[1, 2], [3, 4]]);
$d = $A->det;
BEGIN_PGML
For [\`A = [$A]\`], [\`A^T =\`] [_]{$A->transpose}{12} and [\`\\det A =\`] [_]{$d}{5}.
END_PGML
BEGIN_PGML_HINT
Swap rows and columns.
END_PGML_HINT
BEGIN_PGML_SOLUTION
Transpose by reflecting across the diagonal.
END_PGML_SOLUTION`),
  1,
);

const oneBlank = runProblem(pg(`Context('Vector');\n$v = Compute("<1, 2, 3>");\nBEGIN_PGML\nType [\`v\`]: [_]{$v}{10}\nEND_PGML`), 1);

/** KaTeX's markup for inline `tex`, as TexMath puts it on the page. */
function math(tex: string): string {
  const rendered = renderTex(tex, false);
  if (rendered.error !== undefined) throw new Error(rendered.error);
  return rendered.html;
}

describe('PrintProblem', () => {
  const html = renderToStaticMarkup(<PrintProblem problem={twoBlanks} label="4.2" />);

  it('draws each blank as a line as wide as its input, numbered when there are several', () => {
    expect(html).toContain('Exercise 4.2');
    expect(html).toMatch(/<span class="pg-print-blank" style="width:12ch"><span class="pg-print-blank-number">1<\/span><\/span>/);
    expect(html).toMatch(/<span class="pg-print-blank" style="width:5ch"><span class="pg-print-blank-number">2<\/span><\/span>/);
    expect(html).toContain(math('A = \\begin{bmatrix}1&2\\\\3&4\\end{bmatrix}'));
  });

  it('leaves out inputs, buttons, notes, hint, solution and answers', () => {
    expect(html).not.toMatch(/<input|<button|pg-notes|pg-note|pg-actions|pg-aside/);
    expect(html).not.toContain('Swap rows');
    expect(html).not.toContain('Transpose by');
    for (const blank of twoBlanks.blanks) expect(html).not.toContain(math(valueTex(blank.answer)));
  });

  it('does not number a lone blank', () => {
    const single = renderToStaticMarkup(<PrintProblem problem={oneBlank} label="1" />);
    expect(single).toContain('<span class="pg-print-blank" style="width:10ch"></span>');
  });
});

describe('AnswerKey', () => {
  const html = renderToStaticMarkup(
    <AnswerKey
      problems={[
        { problem: twoBlanks, label: '4.2' },
        { problem: oneBlank, label: '4.3' },
      ]}
    />,
  );

  it('lists every exercise in order under an Answers heading', () => {
    expect(html.startsWith('<h2 class="tex-heading pg-key-title">Answers</h2>')).toBe(true);
    expect(html.indexOf('Exercise 4.2')).toBeLessThan(html.indexOf('Exercise 4.3'));
    expect(html.match(/class="pg-key-entry"/g)).toHaveLength(2);
  });

  it('gives the answers in blank order, matrices and vectors typeset', () => {
    const [transpose, det] = twoBlanks.blanks.map((b) => math(valueTex(b.answer)));
    expect(transpose).toContain('mtable');
    expect(html.indexOf(transpose)).toBeGreaterThan(0);
    expect(html.indexOf(det)).toBeGreaterThan(html.indexOf(transpose));
    expect(html).toContain(math(valueTex(oneBlank.blanks[0].answer)));
    expect(valueTex(oneBlank.blanks[0].answer)).toContain('langle');
  });

  it('adds the solution but never the hint', () => {
    expect(html).toContain('Solution');
    expect(html).toContain('Transpose by reflecting across the diagonal.');
    expect(html).not.toContain('Swap rows');
  });
});
