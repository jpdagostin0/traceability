// WeBWorK problems on paper, for the PDF export: a hardcopy of each problem
// and an optional answer key at the end of the document.
import type { ReactNode } from 'react';
import { flushSync } from 'react-dom';
import { createRoot } from 'react-dom/client';
import { EngineProvider } from '../engine/react';
import type { Engine } from '../engine/types';
import { TexMath } from '../latex/TexMath';
import { Paragraphs, type BlankRenderer } from './ProblemText';
import { shownProblem, type ShownProblem } from './shown';
import { valueTex } from './values';
import './print.css';

/**
 * A problem as a WeBWorK hardcopy prints it: the statement with each blank
 * drawn as a line as wide as its input, and nothing interactive. Blanks are
 * numbered when there are several, to match the answer key. Hints never print.
 */
export function PrintProblem({ problem, label }: ShownProblem) {
  const numbered = problem.blanks.length > 1;
  const blank: BlankRenderer = {
    input: (index, width) => (
      <span className="pg-print-blank" style={{ width: `${width}ch` }}>
        {numbered && <span className="pg-print-blank-number">{index + 1}</span>}
      </span>
    ),
  };
  return (
    <section className="pg-problem pg-print">
      <header className="pg-head">
        <h4 className="pg-title">Exercise {label}</h4>
      </header>
      <Paragraphs paragraphs={problem.statement} blank={blank} />
    </section>
  );
}

/** One exercise's entry in the answer key: its answers in blank order, then its solution. */
export function AnswerKeyEntry({ problem, label }: ShownProblem) {
  return (
    <div className="pg-key-entry">
      <div className="pg-key-head">
        <span className="pg-title">Exercise {label}</span>
      </div>
      <ol className="pg-answers">
        {problem.blanks.map((b, i) => (
          <li key={i}>
            <TexMath tex={valueTex(b.answer)} display={false} />
          </li>
        ))}
      </ol>
      {problem.solution && (
        <div className="pg-key-solution">
          <div className="pg-aside-title">Solution</div>
          <Paragraphs paragraphs={problem.solution} />
        </div>
      )}
    </div>
  );
}

/** The answer key's blocks: a heading, then one entry per exercise, each its own block so pages break between them. */
export function AnswerKey({ problems }: { problems: ShownProblem[] }) {
  return (
    <>
      <h2 className="tex-heading pg-key-title">Answers</h2>
      {problems.map((shown, i) => (
        <AnswerKeyEntry key={i} {...shown} />
      ))}
    </>
  );
}

/** Renders `node` once and returns a static copy of its DOM, leaving no React root behind. */
function staticNodes(engine: Engine, node: ReactNode): Node[] {
  const container = document.createElement('div');
  const root = createRoot(container);
  flushSync(() => root.render(<EngineProvider engine={engine}>{node}</EngineProvider>));
  const nodes = [...container.cloneNode(true).childNodes];
  root.unmount();
  return nodes;
}

/**
 * Replaces the problems in `page`, a print copy of a typeset page, with their
 * hardcopy in the version shown on screen and, with `answers`, appends the
 * answer key to the end of `page`.
 */
export function printProblems(page: HTMLElement, engine: Engine, answers: boolean) {
  const printed: ShownProblem[] = [];
  for (const section of page.querySelectorAll<HTMLElement>('[data-pg-shown]')) {
    const shown = shownProblem(section.dataset.pgShown ?? '');
    if (!shown) continue;
    section.replaceWith(...staticNodes(engine, <PrintProblem {...shown} />));
    printed.push(shown);
  }
  if (answers && printed.length > 0) page.append(...staticNodes(engine, <AnswerKey problems={printed} />));
}
