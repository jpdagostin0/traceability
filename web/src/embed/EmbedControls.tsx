import { useEngine, useEngineState } from "../engine/react";
import type { EngineState } from "../engine/types";
import { formatSeconds } from "../shell/format";
import { Timeline } from "../shell/Timeline";

const selectPlaying = (s: EngineState) => s.playing;
const selectInfo = (s: EngineState) => s.info;
const selectTime = (s: EngineState) => s.time;

/** "Open in Traceability": the full playground with this project, in a new tab. */
export function OpenLink({ href }: { href: string }) {
  return (
    <a
      className="embed-open"
      href={href}
      target="_blank"
      rel="noopener noreferrer"
      title="Open in Traceability"
      data-testid="embed-open"
    >
      <i className="bi bi-box-arrow-up-right" aria-hidden />
      <span className="embed-open-label">Open in Traceability</span>
    </a>
  );
}

/** Play, time and scrubber over the bottom of the render. */
export function EmbedControls({ openHref }: { openHref: string }) {
  const engine = useEngine();
  const playing = useEngineState(selectPlaying);
  const info = useEngineState(selectInfo);
  const time = useEngineState(selectTime);
  const label = playing ? "Pause" : "Play";
  return (
    <div className="embed-controls" data-testid="embed-controls">
      <button
        type="button"
        className="btn btn-play"
        onClick={() => (playing ? engine.pause() : engine.play())}
        disabled={!info}
        title={label}
        aria-label={label}
        data-testid="embed-play"
      >
        <i
          className={`bi ${playing ? "bi-pause-fill" : "bi-play-fill"}`}
          aria-hidden
        />
      </button>
      <span className="readout readout-clock" title="Current time / duration">
        <span className="readout-value">{formatSeconds(time)}</span>
        <span className="readout-muted embed-duration">
          {" "}
          / {info ? formatSeconds(info.duration) : "–"}
        </span>
      </span>
      <Timeline curve={false} />
      <OpenLink href={openHref} />
    </div>
  );
}
