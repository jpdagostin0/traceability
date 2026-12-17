import { useState, type MouseEvent } from 'react';
import { useEngine } from '../engine/react';
import { pdfFileName, typesetPdf, type PdfProgress } from './pdf';

function save(name: string, blob: Blob) {
  const url = URL.createObjectURL(blob);
  const link = document.createElement('a');
  link.href = url;
  link.download = name;
  link.click();
  window.setTimeout(() => URL.revokeObjectURL(url), 1000);
}

function describe(progress: PdfProgress): string {
  return progress.phase === 'views'
    ? `Rendering views ${progress.done}/${progress.total}`
    : `Rendering page ${Math.min(progress.done + 1, progress.total)}/${progress.total}`;
}

/** Saves the typeset document as an A4 PDF; lives in the Compiled tile bar. */
export function PdfButton({ source }: { source: string }) {
  const engine = useEngine();
  const [progress, setProgress] = useState<PdfProgress | null>(null);
  const [error, setError] = useState<string | null>(null);

  const run = async (event: MouseEvent<HTMLButtonElement>) => {
    const article = event.currentTarget.closest('.mosaic-window')?.querySelector<HTMLElement>('.tex-page');
    if (!article) return;
    setError(null);
    setProgress({ phase: 'views', done: 0, total: 0 });
    try {
      save(pdfFileName(source), await typesetPdf(engine, article, setProgress));
    } catch (e) {
      setError(e instanceof Error ? e.message : String(e));
    } finally {
      setProgress(null);
    }
  };

  const label = progress ? `${describe(progress)}…` : error ? `PDF export failed: ${error}` : 'Download PDF';
  return (
    <button
      type="button"
      className={`btn btn-icon${error ? ' is-failed' : ''}`}
      title={label}
      aria-label={label}
      aria-busy={progress !== null}
      onClick={run}
      disabled={progress !== null}
    >
      {progress ? (
        <>
          <span className="spinner-border spinner-border-sm" aria-hidden />
          <span className="btn-icon-text">{describe(progress)}</span>
        </>
      ) : (
        <i className={`bi ${error ? 'bi-exclamation-triangle' : 'bi-file-earmark-pdf'}`} aria-hidden />
      )}
    </button>
  );
}
