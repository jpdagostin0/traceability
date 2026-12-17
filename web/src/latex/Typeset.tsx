import { Component, useEffect, useMemo, useState, type ReactNode } from 'react';
import { latexToHast } from './document';
import { hastToReact } from './hastToReact';
import './typeset.css';

/** Milliseconds of quiet typing before the document is parsed again. */
const debounce = 200;

type Result = { content: ReactNode; error: null } | { content: null; error: string };

function typeset(source: string): Result {
  try {
    return { content: hastToReact(latexToHast(source)), error: null };
  } catch (error) {
    return { content: null, error: error instanceof Error ? error.message : String(error) };
  }
}

function useDebounced<T>(value: T, delay: number): T {
  const [settled, setSettled] = useState(value);
  useEffect(() => {
    const timer = window.setTimeout(() => setSettled(value), delay);
    return () => window.clearTimeout(timer);
  }, [value, delay]);
  return settled;
}

function Problem({ children }: { children: ReactNode }) {
  return (
    <div className="tex-doc-error" role="alert">
      <i className="bi bi-exclamation-triangle" aria-hidden />
      <div>{children}</div>
    </div>
  );
}

class Boundary extends Component<{ children: ReactNode }, { error: string | null }> {
  state = { error: null };

  static getDerivedStateFromError(error: unknown) {
    return { error: error instanceof Error ? error.message : String(error) };
  }

  componentDidUpdate(previous: { children: ReactNode }) {
    if (this.state.error && previous.children !== this.props.children) this.setState({ error: null });
  }

  render() {
    if (this.state.error) return <Problem>The document could not be rendered: {this.state.error}</Problem>;
    return this.props.children;
  }
}

/**
 * A LaTeX document typeset live as a page. The source is parsed once per
 * (debounced) edit; formulas bound to the scene update on their own.
 */
export function Typeset({ source }: { source: string }) {
  const settled = useDebounced(source, debounce);
  const result = useMemo(() => typeset(settled), [settled]);
  const [lastGood, setLastGood] = useState<ReactNode>(null);

  useEffect(() => {
    if (result.content) setLastGood(result.content);
  }, [result]);

  return (
    <div className="tex-view">
      <div className="tex-scroll">
        <article className="tex-page">
          {result.error && <Problem>Could not parse the document: {result.error}</Problem>}
          <Boundary>{result.content ?? lastGood}</Boundary>
        </article>
      </div>
    </div>
  );
}
