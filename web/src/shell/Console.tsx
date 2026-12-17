import { memo, useEffect, useRef } from 'react';
import { goToLuaLine } from '../editors/luaCommands';
import { IconButton } from './buttons';
import { useConsole, type LevelFilter, type LogLevel } from './consoleModel';
import '../styles/console.css';

const levelIcon: Record<LogLevel, string> = {
  error: 'bi-x-circle-fill',
  warn: 'bi-exclamation-triangle-fill',
  info: 'bi-chevron-right',
};

const filters: { value: LevelFilter; label: string }[] = [
  { value: 'all', label: 'All levels' },
  { value: 'warn', label: 'Warnings and errors' },
  { value: 'error', label: 'Errors only' },
];

/** Console tile bar controls: level filter and clear. */
export function ConsoleControls() {
  const [{ filter, total }, model] = useConsole();
  return (
    <>
      <select
        className="form-select form-select-sm console-filter"
        value={filter}
        aria-label="Log levels to show"
        title="Log levels to show"
        onChange={(e) => model.setFilter(e.target.value as LevelFilter)}
      >
        {filters.map((f) => (
          <option key={f.value} value={f.value}>
            {f.label}
          </option>
        ))}
      </select>
      <IconButton icon="bi-slash-circle" label="Clear the console" onClick={model.clear} disabled={total === 0} />
    </>
  );
}

/** Output of `print` and the last script error; the error jumps to its line in the Lua editor. */
export const ConsolePanel = memo(function ConsolePanel() {
  const [{ lines, problem }] = useConsole();
  const body = useRef<HTMLDivElement>(null);

  useEffect(() => {
    if (body.current) body.current.scrollTop = body.current.scrollHeight;
  }, [lines, problem]);

  const where = problem?.line ? `line ${problem.line}: ` : '';
  return (
    <div className={`panel console${problem ? ' has-error' : ''}`}>
      <div className="console-body" ref={body} role="log" data-testid="console">
        {lines.length === 0 && !problem && <div className="console-line is-quiet">print() output appears here.</div>}
        {lines.map((line, i) => (
          <div key={i} className={`console-line is-${line.level}`}>
            <i className={`bi ${levelIcon[line.level]} console-level`} aria-label={line.level} />
            <span>{line.text}</span>
          </div>
        ))}
        {problem && (
          <div className="console-line is-error">
            <i className={`bi ${levelIcon.error} console-level`} aria-label="error" />
            {problem.line ? (
              <button
                type="button"
                className="console-jump"
                title={`Go to line ${problem.line} in the Lua editor`}
                onClick={() => goToLuaLine(problem.line!)}
              >
                {where}
                {problem.message}
              </button>
            ) : (
              <span>{problem.message}</span>
            )}
          </div>
        )}
      </div>
    </div>
  );
});
