import { Fragment, type KeyboardEvent, type ReactNode } from 'react';
import { TexMath } from '../latex/TexMath';
import type { Feedback } from './check';
import type { Inline, Paragraph } from './pgml';

/** How a problem's answer blanks render: the inline input, and its preview and verdict under the paragraph. */
export interface BlankRenderer {
  input(index: number, width: number): ReactNode;
  /** `numbered` when the paragraph has several blanks, so the notes say which is which. Paper has none. */
  notes?(index: number, numbered: boolean): ReactNode;
}

// Punctuation that must stay on the line of the math or blank before it.
const punctuation = /^[.,;:!?)\]}\u2019\u201d'"]+/;

const blanksIn = (nodes: Inline[]): number[] =>
  nodes.flatMap((node) => (node.type === 'blank' ? [node.index] : node.type === 'strong' || node.type === 'em' ? blanksIn(node.children) : []));

/** PGML paragraphs; with `blank`, the answer blanks, and their notes after each paragraph so they never break its lines. */
export function Paragraphs({ paragraphs, blank }: { paragraphs: Paragraph[]; blank?: BlankRenderer }) {
  const one = (node: Inline, key: number): ReactNode => {
    switch (node.type) {
      case 'text':
        return node.text;
      case 'code':
        return <code key={key}>{node.text}</code>;
      case 'strong':
        return <strong key={key}>{render(node.children)}</strong>;
      case 'em':
        return <em key={key}>{render(node.children)}</em>;
      case 'math':
        return <TexMath key={key} tex={node.tex} display={node.display} />;
      case 'blank':
        return <Fragment key={key}>{blank?.input(node.index, node.width)}</Fragment>;
    }
  };
  const render = (nodes: Inline[]): ReactNode[] => {
    const out: ReactNode[] = [];
    for (let i = 0; i < nodes.length; i++) {
      const node = nodes[i];
      const next = nodes[i + 1];
      const after = next?.type === 'text' ? next.text : '';
      const inlineBox = (node.type === 'math' && !node.display) || node.type === 'blank';
      const glued = inlineBox ? punctuation.exec(after)?.[0] : undefined;
      if (glued) {
        out.push(
          <span key={i} className="pg-nowrap">
            {one(node, i)}
            {glued}
          </span>,
          after.slice(glued.length),
        );
        i++;
      } else out.push(one(node, i));
    }
    return out;
  };
  const notes = blank?.notes;
  return paragraphs.map((p, i) => {
    const blanks = notes ? blanksIn(p.children) : [];
    return (
      <Fragment key={i}>
        <div className={`pg-par${p.center ? ' pg-center' : ''}`}>{render(p.children)}</div>
        {notes && blanks.length > 0 && (
          <div className={`pg-notes${p.center ? ' pg-center' : ''}`}>{blanks.map((index) => (
              <Fragment key={index}>{notes(index, blanks.length > 1)}</Fragment>
            ))}</div>
        )}
      </Fragment>
    );
  });
}

/** The look of a blank after a check. */
export const verdictState = (feedback: Feedback | null) =>
  !feedback ? '' : feedback.parseError ? 'is-error' : feedback.score === 1 ? 'is-correct' : feedback.score > 0 ? 'is-partial' : 'is-wrong';

const marks: Record<string, string> = {
  'is-error': 'bi-exclamation-triangle',
  'is-correct': 'bi-check2',
  'is-partial': 'bi-check2',
  'is-wrong': 'bi-x-lg',
};

interface InputProps {
  id: string;
  label: string;
  width: number;
  value: string;
  feedback: Feedback | null;
  onChange: (value: string) => void;
  onSubmit: () => void;
}

/** An answer input in the problem text, with a small mark of its verdict. */
export function AnswerInput({ id, label, width, value, feedback, onChange, onSubmit }: InputProps) {
  const state = verdictState(feedback);
  const onKeyDown = (event: KeyboardEvent<HTMLInputElement>) => {
    if (event.key === 'Enter') {
      event.preventDefault();
      onSubmit();
    }
  };
  return (
    <span className={`pg-blank ${state}`}>
      <input
        id={id}
        className="pg-input"
        type="text"
        size={width}
        value={value}
        spellCheck={false}
        autoComplete="off"
        autoCapitalize="off"
        aria-label={label}
        aria-describedby={`${id}-preview ${id}-feedback`}
        aria-invalid={state === 'is-wrong' || state === 'is-error' ? true : undefined}
        onChange={(event) => onChange(event.target.value)}
        onKeyDown={onKeyDown}
      />
      {state && <i className={`pg-mark bi ${marks[state]}`} aria-hidden />}
    </span>
  );
}

interface NotesProps {
  id: string;
  /** The blank's number, shown when its paragraph has several. */
  number?: number;
  value: string;
  preview: () => string;
  feedback: Feedback | null;
}

/** WeBWorK's typeset preview of what was typed into a blank, and its verdict. */
export function AnswerNotes({ id, number, value, preview, feedback }: NotesProps) {
  let shown: { tex: string } | { error: string } | null = null;
  // After a check, a syntax error shows once, as the verdict.
  if (value.trim() && !feedback?.parseError) {
    try {
      shown = { tex: preview() };
    } catch (error) {
      shown = { error: error instanceof Error ? error.message : String(error) };
    }
  }
  return (
    <div className={`pg-note ${verdictState(feedback)}`}>
      {number !== undefined && (shown || feedback) && <span className="pg-note-number">{number}.</span>}
      {shown && (
        <span className="pg-preview" id={`${id}-preview`} aria-label="Preview">
          {'tex' in shown ? <TexMath tex={shown.tex} display={false} /> : <span className="pg-preview-error">{shown.error}</span>}
        </span>
      )}
      <span className="pg-feedback" id={`${id}-feedback`} role="status">
        {feedback && <Verdict feedback={feedback} />}
      </span>
    </div>
  );
}

function Verdict({ feedback }: { feedback: Feedback }) {
  if (feedback.parseError) {
    return (
      <>
        <i className="bi bi-exclamation-triangle" aria-hidden /> {feedback.message}
      </>
    );
  }
  const verdict =
    feedback.score === 1 ? (
      <>
        <i className="bi bi-check2" aria-hidden /> Correct
      </>
    ) : feedback.score > 0 ? (
      <>{Math.round(feedback.score * 100)}% correct</>
    ) : (
      <>
        <i className="bi bi-x-lg" aria-hidden /> Incorrect
      </>
    );
  return (
    <>
      {verdict}
      {feedback.message && <span className="pg-feedback-message"> {feedback.message}</span>}
    </>
  );
}
