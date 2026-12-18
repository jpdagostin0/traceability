import './renderStatus.css';
import { useEffect, useState, type ReactNode } from 'react';
import { useEngineState } from '../engine/react';
import type { EngineState, ViewProgress } from '../engine/types';

const selectStatus = (s: EngineState) => s.status;
const selectStatusMessage = (s: EngineState) => s.statusMessage;
const selectProgress = (s: EngineState) => s.progress;
const selectProblem = (s: EngineState) => s.problem;

/** Cached loads finish before this many milliseconds and never show the loading screen. */
const showDelay = 150;
/** Length of the fade-out in renderStatus.css. */
const fadeTime = 250;

const megabytes = (bytes: number) => (bytes / 1e6).toFixed(1);

/** What the loading screen says, and how full its bar is (null: the share is not known). */
function describe(progress: ViewProgress | null): { label: string; share: number | null } {
  if (!progress || progress.stage === 'gpu') return { label: 'Starting the GPU', share: null };
  if (progress.stage === 'compile') return { label: 'Compiling', share: null };
  const { loaded, total } = progress;
  // A total smaller than what arrived is stale (a wasm rebuilt under a running dev server).
  if (total === null || loaded > total) return { label: `Downloading renderer (${megabytes(loaded)} MB)`, share: null };
  return { label: `Downloading renderer (${megabytes(loaded)} of ${megabytes(total)} MB)`, share: loaded / total };
}

/** The Tr mark of the top bar, centred on the screens over the render. */
function Mark() {
  return (
    <span className="render-screen-mark" aria-hidden>
      Tr
    </span>
  );
}

/**
 * Covers the render while the view downloads, compiles and starts, from
 * `showDelay` after the start until its first frame is on screen, then fades.
 */
function LoadingScreen() {
  const status = useEngineState(selectStatus);
  const progress = useEngineState(selectProgress);
  const loading = status === 'loading';
  const [shown, setShown] = useState(false);
  const [leaving, setLeaving] = useState(false);

  useEffect(() => {
    if (!loading) return;
    const timer = window.setTimeout(() => setShown(true), showDelay);
    return () => window.clearTimeout(timer);
  }, [loading]);

  useEffect(() => {
    if (loading || !shown) return;
    setLeaving(true);
    const timer = window.setTimeout(() => {
      setShown(false);
      setLeaving(false);
    }, fadeTime);
    return () => window.clearTimeout(timer);
  }, [loading, shown]);

  // A failure replaces the screen at once; only the first frame fades it.
  if (!shown || status === 'unsupported' || status === 'failed') return null;
  const { label, share } = describe(progress);
  const percent = share === null ? null : Math.round(share * 100);
  return (
    <div className={`render-screen${leaving ? ' is-leaving' : ''}`} data-testid="render-loading">
      <div className="render-screen-panel">
        <Mark />
        <div className="render-screen-label" role="status">
          {label}
        </div>
        <div
          className="progress render-screen-progress"
          role="progressbar"
          aria-label="Loading the 3D view"
          aria-valuemin={0}
          aria-valuemax={100}
          aria-valuenow={percent ?? undefined}
        >
          <div
            className={`progress-bar${percent === null ? ' progress-bar-striped progress-bar-animated' : ''}`}
            style={{ width: `${percent ?? 100}%` }}
          />
        </div>
      </div>
    </div>
  );
}

/**
 * What keeps the render from showing, over the render area: the loading
 * screen while the view starts, its failure, and with `problems` the
 * scene's error. `fallback` tells what still works without WebGPU;
 * `action` goes under a failure (e.g. a link to open the full app).
 */
export function RenderStatus({ fallback, problems = false, action }: { fallback?: string; problems?: boolean; action?: ReactNode }) {
  const status = useEngineState(selectStatus);
  const message = useEngineState(selectStatusMessage);
  const problem = useEngineState(selectProblem);

  if (status === 'unsupported' || status === 'failed') {
    const failed = status === 'failed';
    return (
      <div className="render-screen is-error" role="alert" data-testid="render-error">
        <div className="render-screen-panel">
          <Mark />
          <div className={`render-screen-title ${failed ? 'text-danger' : 'text-warning'}`}>
            <i className={`bi ${failed ? 'bi-exclamation-octagon' : 'bi-gpu-card'}`} aria-hidden /> {failed ? 'The 3D view stopped' : 'No WebGPU'}
          </div>
          <p className="render-screen-message">{message}</p>
          {!failed && fallback && <p className="render-screen-hint">{fallback}</p>}
          {action}
        </div>
      </div>
    );
  }
  return (
    <>
      <LoadingScreen />
      {problems && problem && (
        <div className="pl-viewport-status">
          <div className="alert alert-danger small mb-0" role="alert">
            The scene failed: {problem.message}
          </div>
        </div>
      )}
    </>
  );
}
