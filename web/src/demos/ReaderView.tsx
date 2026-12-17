import { useEffect, useRef, type RefObject } from 'react';
import { useEngine, useEngineState } from '../engine/react';
import type { EngineState } from '../engine/types';
import { formatSeconds } from '../shell/format';
import { Timeline } from '../shell/Timeline';

const selectStatus = (s: EngineState) => s.status;
const selectStatusMessage = (s: EngineState) => s.statusMessage;
const selectPlaying = (s: EngineState) => s.playing;
const selectInfo = (s: EngineState) => s.info;
const selectTime = (s: EngineState) => s.time;
const selectProblem = (s: EngineState) => s.problem;

/**
 * Moves the engine's canvas into `host` while mounted, then back into the
 * playground's Render tile, whose own mount only ran once.
 */
function useCanvas(host: RefObject<HTMLDivElement | null>) {
  const engine = useEngine();
  useEffect(() => {
    const previous = document.querySelector<HTMLElement>('.playground .pl-viewport-host');
    const detach = engine.mount(host.current!);
    return () => {
      detach();
      if (previous?.isConnected) engine.mount(previous);
    };
  }, [engine, host]);
}

/**
 * What keeps the render from showing: the view starting or failing, or the
 * scene failing. `fallback` tells what still works without WebGPU.
 */
export function RenderStatus({ fallback }: { fallback?: string }) {
  const status = useEngineState(selectStatus);
  const message = useEngineState(selectStatusMessage);
  const problem = useEngineState(selectProblem);
  if (status === 'loading') {
    return (
      <div className="pl-viewport-status">
        <div className="d-flex align-items-center gap-2 text-body-secondary small">
          <div className="spinner-border spinner-border-sm" role="status" aria-hidden="true" />
          Starting the 3D view…
        </div>
      </div>
    );
  }
  if (status === 'unsupported' || status === 'failed' || problem) {
    return (
      <div className="pl-viewport-status">
        <div className={`alert ${status === 'unsupported' ? 'alert-warning' : 'alert-danger'} small mb-0`} role="alert">
          {problem ? `The scene failed: ${problem.message}` : message}
          {status === 'unsupported' && fallback && <div className="mt-1 text-body-secondary">{fallback}</div>}
        </div>
      </div>
    );
  }
  return null;
}

/** The chapter's live render with play, time and scrubber below it. */
export function ReaderView() {
  const engine = useEngine();
  const host = useRef<HTMLDivElement>(null);
  const playing = useEngineState(selectPlaying);
  const info = useEngineState(selectInfo);
  const time = useEngineState(selectTime);
  useCanvas(host);
  const label = playing ? 'Pause (Space)' : 'Play (Space)';

  return (
    <div className="demos-view">
      <div className="pl-viewport demos-view-canvas" data-testid="demo-render">
        <div ref={host} className="demos-view-host" />
        <RenderStatus fallback="The text and its live values still follow the timeline." />
      </div>
      <div className="demos-view-controls">
        <button
          type="button"
          className="btn btn-play"
          onClick={() => (playing ? engine.pause() : engine.play())}
          disabled={!info}
          title={label}
          aria-label={label}
          data-testid="demo-play"
        >
          <i className={`bi ${playing ? 'bi-pause-fill' : 'bi-play-fill'}`} aria-hidden />
        </button>
        <span className="readout readout-clock" title="Current time / duration">
          <span className="readout-value">{formatSeconds(time)}</span>
          <span className="readout-muted"> / {info ? formatSeconds(info.duration) : '–'}</span>
        </span>
        <Timeline curve={false} />
        <button type="button" className="btn btn-icon" onClick={() => engine.resetCamera()} title="Reset the camera" aria-label="Reset the camera">
          <i className="bi bi-arrow-counterclockwise" aria-hidden />
        </button>
      </div>
    </div>
  );
}
