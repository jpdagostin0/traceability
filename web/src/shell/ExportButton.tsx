import { useState } from 'react';
import { useEngine, useEngineState } from '../engine/react';
import type { EngineState } from '../engine/types';

const selectReady = (s: EngineState) => s.status === 'ready' && s.frame !== null;

function download(name: string, data: string) {
  const url = URL.createObjectURL(new Blob([data], { type: 'model/obj' }));
  const link = document.createElement('a');
  link.href = url;
  link.download = name;
  link.click();
  window.setTimeout(() => URL.revokeObjectURL(url), 1000);
}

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
      download(name, data);
    } catch (e) {
      setError(e instanceof Error ? e.message : String(e));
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
