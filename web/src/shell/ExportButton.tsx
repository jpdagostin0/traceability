import { useState } from 'react';
import { useEngine, useEngineState } from '../engine/react';
import type { EngineState } from '../engine/types';
import { download } from './download';
import { errorMessage } from './format';

const selectReady = (s: EngineState) => s.status === 'ready' && s.frame !== null;

/** Saves the frame on screen as a Wavefront OBJ file. */
export function ExportButton() {
  const engine = useEngine();
  const ready = useEngineState(selectReady);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const run = async () => {
    setBusy(true);
    setError(null);
    try {
      const { name, data } = await engine.exportObj();
      download(name, new Blob([data], { type: 'model/obj' }));
    } catch (e) {
      setError(errorMessage(e));
    } finally {
      setBusy(false);
    }
  };

  return (
    <button
      type="button"
      className={`btn btn-outline-secondary btn-export${error ? ' is-failed' : ''}`}
      onClick={run}
      disabled={!ready || busy}
      title={error ? `Export failed: ${error}` : 'Download the current frame as Wavefront OBJ'}
    >
      {busy ? (
        <span className="spinner-border spinner-border-sm" aria-hidden />
      ) : (
        <i className={`bi ${error ? 'bi-exclamation-triangle' : 'bi-download'}`} aria-hidden />
      )}
      <span className="btn-export-label">Export OBJ</span>
    </button>
  );
}
