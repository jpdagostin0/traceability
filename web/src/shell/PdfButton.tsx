import { useState, type MouseEvent } from 'react';
import { useEngine } from '../engine/react';
import { download } from './download';
import { errorMessage } from './format';
import { pdfFileName, typesetPdf, type PdfProgress } from './pdf';
import { usePdfOptions } from './pdfOptions';

function describe(progress: PdfProgress): string {
  return progress.phase === 'views'
    ? `Rendering views ${progress.done}/${progress.total}`
    : `Rendering page ${Math.min(progress.done + 1, progress.total)}/${progress.total}`;
}

/** Saves the typeset document as an A4 PDF, with the answer key if Compiled > Include answers is on; lives in the Compiled tile bar. */
export function PdfButton({ source }: { source: string }) {
  const engine = useEngine();
  const [progress, setProgress] = useState<PdfProgress | null>(null);
  const [error, setError] = useState<string | null>(null);
  const options = usePdfOptions();

  const run = async (event: MouseEvent<HTMLButtonElement>) => {
    const article = event.currentTarget.closest('.mosaic-window')?.querySelector<HTMLElement>('.tex-page');
    if (!article) return;
    setError(null);
    setProgress({ phase: 'views', done: 0, total: 0 });
    try {
      download(pdfFileName(source), await typesetPdf(engine, article, options, setProgress));
    } catch (e) {
      setError(errorMessage(e));
    } finally {
      setProgress(null);
    }
  };

  const idle = options.answers ? 'Download PDF with answers' : 'Download PDF';
  const label = progress ? `${describe(progress)}…` : error ? `PDF export failed: ${error}` : idle;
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
