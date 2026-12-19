import { useEffect, useRef, type RefObject } from 'react';
import { useEngine, useEngineState } from '../engine/react';
import type { EngineState } from '../engine/types';
import { formatSeconds } from '../shell/format';
import { Timeline } from '../shell/Timeline';
import { KeyboardHelp } from '../viewport/access/KeyboardHelp';
import { RenderRegion } from '../viewport/access/RenderRegion';
import { NarrationControls, NarrationOverlay } from '../narration/NarrationOverlay';
import { ParamsPanel } from '../viewport/ParamsPanel';
import { RenderStatus } from '../viewport/RenderStatus';

const selectPlaying = (s: EngineState) => s.playing;
const selectInfo = (s: EngineState) => s.info;
const selectTime = (s: EngineState) => s.time;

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
 * The chapter's live render with play, time and scrubber below it; `title`
 * and `description` (the chapter's) label it for screen readers.
 */
export function ReaderView({ title, description }: { title: string; description: string | null }) {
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
        <RenderRegion hostRef={host} className="demos-view-host" title={title} description={description} testId="render-region" />
        <RenderStatus fallback="The text and its live values still follow the timeline." problems />
        <ParamsPanel />
        <NarrationOverlay />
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
        <NarrationControls />
        <KeyboardHelp placement="above" />
      </div>
    </div>
  );
}
