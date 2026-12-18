import './access.css';
import { useId } from 'react';
import { usePopover } from '../../shell/usePopover';
import { keyHelp } from './keyHelp';

/**
 * "Keyboard": a button opening the list of the render's keys, above it
 * (control bars under the render) or below it (tile title bars).
 */
export function KeyboardHelp({
  camera = true,
  tools = false,
  placement,
  className = 'btn btn-icon',
}: {
  camera?: boolean;
  tools?: boolean;
  placement: 'above' | 'below';
  className?: string;
}) {
  const { open, setOpen, root } = usePopover<HTMLDivElement>();
  const id = useId();
  return (
    <div className="key-help" ref={root}>
      <button
        type="button"
        className={className}
        onClick={() => setOpen(!open)}
        title="Keyboard"
        aria-label="Keyboard"
        aria-expanded={open}
        aria-controls={open ? id : undefined}
        data-testid="key-help"
      >
        <i className="bi bi-keyboard" aria-hidden />
      </button>
      {open && (
        <div id={id} className={`key-help-panel is-${placement}`} role="dialog" aria-label="Keyboard" data-testid="key-help-panel">
          <p className="key-help-title">Keyboard (with the view focused)</p>
          <dl>
            {keyHelp({ camera, tools }).map(({ keys, action }) => (
              <div className="key-help-row" key={action}>
                <dt>
                  {keys.map((key) => (
                    <kbd key={key}>{key}</kbd>
                  ))}
                </dt>
                <dd>{action}</dd>
              </div>
            ))}
          </dl>
        </div>
      )}
    </div>
  );
}
