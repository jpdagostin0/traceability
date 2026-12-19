import { useEffect, useRef, useState } from 'react';
import { useEngine, useEngineState } from '../engine/react';
import type { EngineState } from '../engine/types';
import { useBarSettings } from './barSettings';
import { formatSeconds, formatValue } from './format';
import type { Layout, PanelId } from './layout';
import { MenuBar } from './menus/DropUp';
import { AnnotateMenu, CameraMenu, CompiledMenu, FileMenu, LatexMenu, RenderMenu, StatsMenu, WindowsMenu } from './menus/menus';
import { useNotice } from './notice';
import { Timeline } from './Timeline';
import { NarrationControls } from '../narration/NarrationOverlay';
import '../styles/menubar.css';

const selectPlaying = (s: EngineState) => s.playing;
const selectInfo = (s: EngineState) => s.info;
const selectTime = (s: EngineState) => s.time;
const selectFrame = (s: EngineState) => s.frame;
const selectProblem = (s: EngineState) => s.problem;
const selectFrameTime = (s: EngineState) => s.frameTime;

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
      <span className="readout-label" style={{ color: `var(--mk-${tone}-text)` }}>
        {label}
      </span>
      <span className="readout-value">{value}</span>
      {unit && <span className="readout-muted">{unit}</span>}
    </span>
  );
}

/** A script error, shown whatever else the bar shows. */
function Problem() {
  const info = useEngineState(selectInfo);
  const problem = useEngineState(selectProblem);
  if (!problem) return null;
  return (
    <span className="readout readout-problem" title={problem.message}>
      <i className={`bi ${info ? 'bi-exclamation-triangle-fill' : 'bi-x-circle-fill'}`} aria-hidden />
      {!info && ' Script error'}
    </span>
  );
}

/** Measurements of the frame on screen, and every track's value at this time. */
function Measurements() {
  const frame = useEngineState(selectFrame);
  const info = useEngineState(selectInfo);
  if (!frame) return info ? <span className="readout readout-muted">No frame</span> : null;
  return (
    <span className="readouts" data-testid="measurements">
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
    </span>
  );
}

/** Frames shown in the last second, counted from the frames the engine receives. */
function useFramesPerSecond(frame: unknown): number {
  const stamps = useRef<number[]>([]);
  const [fps, setFps] = useState(0);
  useEffect(() => {
    const now = performance.now();
    stamps.current = [...stamps.current.filter((t) => now - t < 1000), now];
    setFps(stamps.current.length);
    // Without new frames the count decays to zero.
    const timer = window.setTimeout(() => setFps(stamps.current.filter((t) => performance.now() - t < 1000).length), 1000);
    return () => window.clearTimeout(timer);
  }, [frame]);
  return fps;
}

/** Frames per second, script time per frame and the triangle count. */
function FrameStatsReadout() {
  const frame = useEngineState(selectFrame);
  const frameTime = useEngineState(selectFrameTime);
  const fps = useFramesPerSecond(frame);
  return (
    <span className="readouts" data-testid="frame-stats">
      <Stat label="fps" value={String(fps)} title="Frames received in the last second" tone="purple" />
      <Stat label="ms" value={frameTime === null ? '–' : frameTime.toFixed(1)} title="Script time for the last frame" tone="yellow" />
      <Stat label="tri" value={frame ? String(frame.triangles) : '–'} title="Triangles in the frame" tone="red" />
    </span>
  );
}

/** The outcome or progress of the last menu action. */
function BarNotice() {
  const notice = useNotice();
  if (!notice) return null;
  return (
    <span className={`bar-notice is-${notice.kind}`} role="status" title={notice.text} data-testid="bar-notice">
      {notice.text}
    </span>
  );
}

/** Props of `BottomBar`: the layout the Windows and Stats/Timeline menus edit. */
export interface BottomBarProps {
  layout: Layout;
  onToggleTile: (id: PanelId) => void;
  onResetLayout: () => void;
}

/** The menus, playback, the timeline scrubber and the readouts Stats/Timeline picks. */
export function BottomBar({ layout, onToggleTile, onResetLayout }: BottomBarProps) {
  const settings = useBarSettings();
  return (
    <footer className="bottombar">
      <MenuBar>
        <WindowsMenu layout={layout} onToggle={onToggleTile} onReset={onResetLayout} />
        <FileMenu />
        <RenderMenu />
        <CompiledMenu layout={layout} />
        <LatexMenu layout={layout} />
        <CameraMenu />
        <AnnotateMenu />
        <StatsMenu layout={layout} onToggle={onToggleTile} />
      </MenuBar>
      <PlayButton />
      <Clock />
      <Timeline curve={settings.curve} />
      <NarrationControls />
      {settings.measurements && <Measurements />}
      {settings.frameStats && <FrameStatsReadout />}
      <Problem />
      <BarNotice />
    </footer>
  );
}
