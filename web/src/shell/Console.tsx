import { useEffect, useRef, useState } from 'react';
import { useEngineState } from '../engine/react';
import type { EngineState } from '../engine/types';
import { storageKeys } from './defaults';

const selectLogs = (s: EngineState) => s.logs;
const selectProblem = (s: EngineState) => s.problem;

/** Script output and the last error, in a strip that folds under the Lua editor. */
export function Console() {
  const logs = useEngineState(selectLogs);
  const problem = useEngineState(selectProblem);
  const [open, setOpen] = useState(() => localStorage.getItem(storageKeys.console) === 'open');
  const body = useRef<HTMLDivElement>(null);

  useEffect(() => {
    localStorage.setItem(storageKeys.console, open ? 'open' : 'closed');
  }, [open]);

  useEffect(() => {
    if (open && body.current) body.current.scrollTop = body.current.scrollHeight;
  }, [open, logs, problem]);

  const where = problem?.line ? `line ${problem.line}: ` : '';
  const summary = problem ? (
    <span className="console-summary is-error">
      <i className="bi bi-x-circle-fill" aria-hidden /> {where}
      {problem.message}
    </span>
  ) : logs.length > 0 ? (
    <span className="console-summary">{logs[logs.length - 1]}</span>
  ) : (
    <span className="console-summary is-quiet">No output</span>
  );

  return (
    <section className={`console${open ? ' is-open' : ''}${problem ? ' has-error' : ''}`}>
      <button type="button" className="console-bar" onClick={() => setOpen(!open)} aria-expanded={open}>
        <i className={`bi ${open ? 'bi-chevron-down' : 'bi-chevron-right'}`} aria-hidden />
        <span className="console-title">Console</span>
        {logs.length > 0 && <span className="console-count">{logs.length}</span>}
        {!open && summary}
      </button>
      {open && (
        <div className="console-body" ref={body} role="log">
          {logs.length === 0 && !problem && <div className="console-line is-quiet">print() output appears here.</div>}
          {logs.map((line, i) => (
            <div key={i} className="console-line">
              {line}
            </div>
          ))}
          {problem && (
            <div className="console-line is-error">
              {where}
              {problem.message}
            </div>
          )}
        </div>
      )}
    </section>
  );
}
