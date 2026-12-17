import 'bootstrap-icons/font/bootstrap-icons.min.css';
import './viewport.css';
import { useEffect, useRef } from 'react';
import { insertAnnotation, removeAnnotations } from '../editors/luaCommands';
import { useEngine, useEngineState } from '../engine/react';
import { useColorMode } from '../theme/colorMode';
import { palettes } from '../theme/monokai';
import { penColors } from './penColors';

/** The Bevy viewport; its tools live in the Camera and Annotate menus. */
export function Viewport() {
  const engine = useEngine();
  const host = useRef<HTMLDivElement>(null);
  const status = useEngineState((state) => state.status);
  const statusMessage = useEngineState((state) => state.statusMessage);
  const mode = useColorMode();

  useEffect(() => engine.mount(host.current!), [engine]);

  // Strokes and labels drawn here become Lua in the script's `pipeline.annotate`.
  useEffect(() => {
    engine.setAnnotationSink((edit) => (edit.kind === 'add' ? insertAnnotation(edit.lines, edit.select) : removeAnnotations()));
    return () => engine.setAnnotationSink(null);
  }, [engine]);

  useEffect(() => {
    engine.setDark(mode === 'dark');
    // Keep the pen on the same palette entry when the palette changes.
    const other = palettes[mode === 'dark' ? 'light' : 'dark'];
    const name = penColors.find((key) => other[key] === engine.getState().pen.color);
    if (name) engine.setPen({ color: palettes[mode][name] });
  }, [engine, mode]);

  return (
    <div className="pl-viewport">
      <div ref={host} className="pl-viewport-host" />
      {status === 'loading' && (
        <div className="pl-viewport-status">
          <div className="d-flex align-items-center gap-2 text-body-secondary small">
            <div className="spinner-border spinner-border-sm" role="status" aria-hidden="true" />
            Starting the 3D view…
          </div>
        </div>
      )}
      {(status === 'unsupported' || status === 'failed') && (
        <div className="pl-viewport-status">
          <div className={`alert ${status === 'failed' ? 'alert-danger' : 'alert-warning'} small mb-0`} role="alert">
            <div className="fw-semibold mb-1">
              <i className={`bi ${status === 'failed' ? 'bi-exclamation-octagon' : 'bi-gpu-card'} me-2`} />
              {status === 'failed' ? 'The 3D view stopped' : 'No WebGPU'}
            </div>
            {statusMessage}
            {status === 'unsupported' && (
              <div className="mt-1 text-body-secondary">Scripts still run: measurements and the timeline keep working.</div>
            )}
          </div>
        </div>
      )}
    </div>
  );
}
