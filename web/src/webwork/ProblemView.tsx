import { useEffect, useId, useMemo, useState } from 'react';
import { TexMath } from '../latex/TexMath';
import { checkAnswer, previewTex, type Feedback } from './check';
import { FormulaError } from './math';
import { PGError, runProblem, type Problem } from './problem';
import { AnswerInput, AnswerNotes, Paragraphs, type BlankRenderer } from './ProblemText';
import { newSeed } from './random';
import { showProblem } from './shown';
import { valueTex } from './values';

const seedPrefix = 'webwork-seed:';

/** The reader's version of a problem lasts for the browser session; "New version" replaces it. */
function storedSeed(key: string): number {
  try {
    const stored = Number(sessionStorage.getItem(seedPrefix + key));
    if (Number.isInteger(stored) && stored > 0) return stored;
    const seed = newSeed() || 1;
    sessionStorage.setItem(seedPrefix + key, String(seed));
    return seed;
  } catch {
    return newSeed() || 1;
  }
}

function storeSeed(key: string, seed: number) {
  try {
    sessionStorage.setItem(seedPrefix + key, String(seed));
  } catch {
    // Without storage the version lasts until the page is left.
  }
}

interface Props {
  source: string;
  path: string;
  label: string;
  seedKey: string;
}

/** A PG problem with its answer blanks and the Check / hint / answer / new version controls. */
export default function ProblemView({ source, path, label, seedKey }: Props) {
  const [seed, setSeed] = useState(() => storedSeed(seedKey));
  const run = useMemo(() => {
    try {
      return { problem: runProblem(source, seed) };
    } catch (error) {
      if (error instanceof PGError || error instanceof FormulaError) return { error: error.message };
      return { error: error instanceof Error ? error.message : String(error) };
    }
  }, [source, seed]);

  if ('error' in run) {
    return (
      <div className="pg-problem pg-broken" role="alert">
        <i className="bi bi-exclamation-triangle" aria-hidden />
        <div>
          Exercise {label}: <code>{path}</code>, {run.error}
        </div>
      </div>
    );
  }
  const renew = () => {
    const next = newSeed() || 1;
    storeSeed(seedKey, next);
    setSeed(next);
  };
  // A new version or an edited file starts with empty blanks.
  return <Attempt key={`${seed}:${source}`} problem={run.problem} label={label} onNewVersion={renew} />;
}

function Attempt({ problem, label, onNewVersion }: { problem: Problem; label: string; onNewVersion: () => void }) {
  const id = useId();
  const [inputs, setInputs] = useState<string[]>(() => problem.blanks.map(() => ''));
  const [feedback, setFeedback] = useState<(Feedback | null)[]>(() => problem.blanks.map(() => null));
  const [hint, setHint] = useState(false);
  const [answer, setAnswer] = useState(false);
  useEffect(() => showProblem(id, { problem, label }), [id, problem, label]);

  const check = () => setFeedback(problem.blanks.map((blank, i) => (inputs[i].trim() ? checkAnswer(blank.answer, inputs[i]) : null)));
  const type = (index: number, value: string) => {
    setInputs((all) => all.map((v, i) => (i === index ? value : v)));
    setFeedback((all) => all.map((f, i) => (i === index ? null : f)));
  };
  const graded = feedback.filter((f): f is Feedback => f !== null && !f.parseError);
  const total = graded.length > 0 ? feedback.reduce((sum, f) => sum + (f && !f.parseError ? f.score : 0), 0) / problem.blanks.length : null;

  const blank: BlankRenderer = {
    input: (index, width) => (
      <AnswerInput
        id={`${id}-${index}`}
        label={`Exercise ${label}, answer ${index + 1}`}
        width={width}
        value={inputs[index]}
        feedback={feedback[index]}
        onChange={(value) => type(index, value)}
        onSubmit={check}
      />
    ),
    notes: (index, numbered) => (
      <AnswerNotes
        id={`${id}-${index}`}
        number={numbered ? index + 1 : undefined}
        value={inputs[index]}
        preview={() => previewTex(problem.blanks[index].answer, inputs[index])}
        feedback={feedback[index]}
      />
    ),
  };

  return (
    <section className="pg-problem" aria-labelledby={`${id}-title`} data-pg-shown={id}>
      <header className="pg-head">
        {/* h3: exercises follow \section (h2) or \subsection (h3) headings, and a skipped level breaks screen readers' outline. */}
        <h3 className="pg-title" id={`${id}-title`}>
          Exercise {label}
        </h3>
        {total !== null && (
          <span className={`pg-score ${total === 1 ? 'is-correct' : total > 0 ? 'is-partial' : 'is-wrong'}`} role="status">
            Score {Math.round(total * 100)}%
          </span>
        )}
      </header>
      <Paragraphs paragraphs={problem.statement} blank={blank} />
      <div className="pg-actions">
        <button type="button" className="pg-button pg-check" onClick={check}>
          <i className="bi bi-check2" aria-hidden /> Check
        </button>
        {problem.hint && (
          <button type="button" className="pg-button" aria-expanded={hint} aria-controls={`${id}-hint`} onClick={() => setHint(!hint)}>
            {hint ? 'Hide hint' : 'Show hint'}
          </button>
        )}
        <button type="button" className="pg-button" aria-expanded={answer} aria-controls={`${id}-answer`} onClick={() => setAnswer(!answer)}>
          {answer ? 'Hide answer' : 'Show answer'}
        </button>
        <button type="button" className="pg-button" onClick={onNewVersion} title="The same problem with new numbers">
          <i className="bi bi-arrow-counterclockwise" aria-hidden /> New version
        </button>
      </div>
      {hint && problem.hint && (
        <div className="pg-aside pg-hint" id={`${id}-hint`}>
          <div className="pg-aside-title">Hint</div>
          <Paragraphs paragraphs={problem.hint} />
        </div>
      )}
      {answer && (
        <div className="pg-aside pg-solution" id={`${id}-answer`}>
          <div className="pg-aside-title">Answer</div>
          <ol className="pg-answers">
            {problem.blanks.map((b, i) => (
              <li key={i}>
                <TexMath tex={valueTex(b.answer)} display={false} />
              </li>
            ))}
          </ol>
          {problem.solution && <Paragraphs paragraphs={problem.solution} />}
        </div>
      )}
    </section>
  );
}
