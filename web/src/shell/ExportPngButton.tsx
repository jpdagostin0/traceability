import { useState } from 'react';
import { useEngine, useEngineState } from '../engine/react';
import type { EngineState } from '../engine/types';

const selectReady = (s: EngineState) => s.status === 'ready' && s.frame !== null && s.camera !== null;
const selectTitle = (s: EngineState) => s.info?.title ?? 'view';

/** Pixels of the exported image: 1920 x 1440, the stills' 4:3. */
const size = { width: 1920, height: 1440 };

function slug(text: string): string {
  return (
    text
      .toLowerCase()
      .replace(/[^a-z0-9]+/g, '-')
      .replace(/^-|-$/g, '') || 'view'
  );
}

/** Saves the current view (time, camera and annotations) as a PNG image. */
export function ExportPngButton() {
  const engine = useEngine();
  const ready = useEngineState(selectReady);
  const title = useEngineState(selectTitle);
  const [busy, setBusy] = useState(false);
  const [error, setError] = useState<string | null>(null);

  const run = async () => {
    setBusy(true);
    setError(null);
    try {
      const blob = await engine.exportPng(size);
      const url = URL.createObjectURL(blob);
      const link = document.createElement('a');
      link.href = url;
      link.download = `${slug(title)}-t${engine.getState().time.toFixed(2)}.png`;
      link.click();
      window.setTimeout(() => URL.revokeObjectURL(url), 1000);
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
      title={error ? `Export failed: ${error}` : 'Download the current view as a PNG image'}
    >
      {busy ? (
        <span className="spinner-border spinner-border-sm" aria-hidden />
      ) : (
        <i className={`bi ${error ? 'bi-exclamation-triangle' : 'bi-image'}`} aria-hidden />
      )}
      <span className="btn-export-label">Export PNG</span>
    </button>
  );
}
