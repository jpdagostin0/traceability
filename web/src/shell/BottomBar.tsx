import { useEngine, useEngineState } from '../engine/react';
import type { EngineState } from '../engine/types';
import { RenderVideoButton } from '../video/RenderVideoButton';
import { ExportButton } from './ExportButton';
import { ExportPngButton } from './ExportPngButton';
import { formatSeconds, formatValue } from './format';
import { Timeline } from './Timeline';

const selectPlaying = (s: EngineState) => s.playing;
const selectInfo = (s: EngineState) => s.info;
const selectTime = (s: EngineState) => s.time;
const selectFrame = (s: EngineState) => s.frame;
const selectProblem = (s: EngineState) => s.problem;

function PlayButton() {
  const engine = useEngine();
  const playing = useEngineState(selectPlaying);
  const info = useEngineState(selectInfo);
  const label = playing ? 'Pause (Space)' : 'Play (Space)';
  return (
    <button
      type="button"
      className="btn btn-play"
      onClick={() => (playing ? engine.pause() : engine.play())}
      disabled={!info}
      title={label}
      aria-label={label}
    >
      <i className={`bi ${playing ? 'bi-pause-fill' : 'bi-play-fill'}`} aria-hidden />
    </button>
  );
}

function Clock() {
  const time = useEngineState(selectTime);
  const info = useEngineState(selectInfo);
  return (
    <span className="readout readout-clock" title="Current time / duration">
      <span className="readout-value">{formatSeconds(time)}</span>
      <span className="readout-muted"> / {info ? formatSeconds(info.duration) : '–'}</span>
    </span>
  );
}

function Stat({ label, value, unit, title, tone }: { label: string; value: string; unit?: string; title: string; tone: string }) {
  return (
    <span className="readout readout-stat" title={title}>
      <span className="readout-label" style={{ color: `var(--mk-${tone})` }}>
        {label}
      </span>
      <span className="readout-value">{value}</span>
      {unit && <span className="readout-muted">{unit}</span>}
    </span>
  );
}

/** Measurements of the frame on screen, and every track's value at this time. */
function Measurements() {
  const frame = useEngineState(selectFrame);
  const info = useEngineState(selectInfo);
  const problem = useEngineState(selectProblem);

  if (!info && problem) {
    return (
      <span className="readout readout-problem" title={problem.message}>
        <i className="bi bi-x-circle-fill" aria-hidden /> Script error
      </span>
    );
  }
  if (!frame) return <span className="readout readout-muted">No frame</span>;

  return (
    <span className="readouts">
      <Stat label="V" value={formatValue(frame.volume)} title="Measured volume of the mesh" tone="green" />
      <Stat label="A" value={formatValue(frame.area)} title="Measured surface area of the mesh" tone="cyan" />
      {info?.tracks.map((track) => (
        <Stat
          key={track.name}
          label={track.name}
          value={track.name in frame.values ? formatValue(frame.values[track.name]) : '–'}
          unit={track.unit}
          title={`Track "${track.name}" at this time`}
          tone="orange"
        />
      ))}
      {problem && (
        <span className="readout readout-problem" title={problem.message}>
          <i className="bi bi-exclamation-triangle-fill" aria-hidden />
        </span>
      )}
    </span>
  );
}

/** Playback, the timeline scrubber, live measurements and export. */
export function BottomBar() {
  return (
    <footer className="bottombar">
      <PlayButton />
      <Clock />
      <Timeline />
      <Measurements />
      <ExportPngButton />
      <RenderVideoButton />
      <ExportButton />
    </footer>
  );
}
