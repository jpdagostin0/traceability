import '../styles/playback.css';
import { memo, useMemo, useRef, useState, type PointerEvent } from 'react';
import { useEngine, useEngineState } from '../engine/react';
import type { EngineState, ScriptInfo, TimelineSamples } from '../engine/types';
import { sectionAt } from './sections';
import { formatSeconds, formatValue } from './format';

const selectInfo = (s: EngineState) => s.info;
const selectTime = (s: EngineState) => s.time;
const selectSamples = (s: EngineState) => s.samples;
const selectPlaying = (s: EngineState) => s.playing;

const width = 1000;
const height = 100;
/** Room above and below the curve inside the box. */
const padding = { top: 12, bottom: 10 };

/** The sampled volume as SVG paths in a 1000 x 100 box, stretched to the timeline. */
function curvePaths(samples: TimelineSamples, duration: number) {
  const { times, volumes } = samples;
  if (times.length < 2 || duration <= 0) return null;
  let min = Infinity;
  let max = -Infinity;
  for (const v of volumes) {
    if (!Number.isFinite(v)) continue;
    min = Math.min(min, v);
    max = Math.max(max, v);
  }
  if (!Number.isFinite(min)) return null;
  const span = max - min || 1;
  const points = Array.from(times, (t, i) => {
    const x = (t / duration) * width;
    const y =
      max === min
        ? height / 2
        : height - padding.bottom - ((volumes[i] - min) / span) * (height - padding.top - padding.bottom);
    return `${x.toFixed(1)},${y.toFixed(1)}`;
  });
  const line = `M${points.join('L')}`;
  const area = `${line}L${width},${height}L0,${height}Z`;
  return { line, area, min, max };
}

function Curve({ samples, duration }: { samples: TimelineSamples | null; duration: number }) {
  const paths = useMemo(() => (samples ? curvePaths(samples, duration) : null), [samples, duration]);
  if (!paths) return null;
  return (
    <svg className="timeline-curve" viewBox={`0 0 ${width} ${height}`} preserveAspectRatio="none" aria-hidden>
      <path className="timeline-area" d={paths.area} />
      <path className="timeline-line" d={paths.line} />
    </svg>
  );
}

/** A round time step that puts at most about a dozen grid lines on the timeline. */
function gridStep(duration: number): number {
  const rough = duration / 12;
  const power = 10 ** Math.floor(Math.log10(rough));
  return [1, 2, 5, 10].map((m) => m * power).find((step) => step >= rough) ?? 10 * power;
}

function Grid({ duration }: { duration: number }) {
  const step = gridStep(duration);
  return <div className="timeline-grid" style={{ backgroundSize: `${(step / duration) * 100}% 100%` }} aria-hidden />;
}

const trackColors = ['orange', 'cyan', 'purple', 'yellow', 'red', 'green'];

/** Rows of keyframes stack up to this many; more tracks share one row. */
const maxKeyRows = 3;

/**
 * Keyframes of the tracks that change (a track with one key is a constant,
 * nothing to scrub to), one row per track, or all in one row when there
 * are more than `maxKeyRows`, so the bar never fills with stacked rows.
 */
const Keyframes = memo(function Keyframes({ info }: { info: ScriptInfo }) {
  const tracks = info.tracks
    .map((track, index) => ({ track, color: `var(--mk-${trackColors[index % trackColors.length]})` }))
    .filter(({ track }) => track.keyframes.length > 1);
  const rows = tracks.length > maxKeyRows ? [tracks] : tracks.map((entry) => [entry]);
  return (
    <div className="timeline-keys" aria-hidden>
      {rows.map((row, r) => (
        <div key={r} className="timeline-key-row">
          {row.flatMap(({ track, color }) => track.keyframes.map((key, i) => (
            <span
              key={`${track.name}-${i}`}
              className="timeline-key"
              style={{ left: `${(key.time / info.duration) * 100}%`, color }}
              title={`${track.name} = ${formatValue(key.value)}${track.unit ? ` ${track.unit}` : ''} at ${formatSeconds(key.time)} (${key.easing})`}
            />
          )))}
        </div>
      ))}
    </div>
  );
});

/** Section starts as full-height ticks; the first at 0 needs none. */
const Sections = memo(function Sections({ info }: { info: ScriptInfo }) {
  return (
    <div className="timeline-sections" aria-hidden>
      {info.sections
        .filter((section) => section.time > 0)
        .map((section) => (
          <span
            key={`${section.time}-${section.name}`}
            className="timeline-section"
            style={{ left: `${(section.time / info.duration) * 100}%` }}
          />
        ))}
    </div>
  );
});

/** Camera keyframes of `t.camera` as ticks along the top of the scrubber. */
const CameraKeys = memo(function CameraKeys({ info }: { info: ScriptInfo }) {
  return (
    <div className="timeline-camera" aria-hidden>
      {info.camera.map((key) => (
        <span
          key={key.time}
          className="timeline-camera-key"
          style={{ left: `${(key.time / info.duration) * 100}%` }}
          title={`Camera keyframe at ${formatSeconds(key.time)}`}
        />
      ))}
    </div>
  );
});

/** The value of the sampled curve nearest to `time`. */
function sampleAt(samples: TimelineSamples | null, time: number): number | null {
  if (!samples || samples.times.length === 0) return null;
  let best = 0;
  for (let i = 1; i < samples.times.length; i++) {
    if (Math.abs(samples.times[i] - time) < Math.abs(samples.times[best] - time)) best = i;
  }
  return samples.volumes[best];
}

/**
 * The scrubber: the volume sampled across the script's duration (unless
 * `curve` is off), the keyframes of every track and of the camera, and a
 * playhead. Dragging seeks continuously.
 */
export function Timeline({ curve = true }: { curve?: boolean }) {
  const engine = useEngine();
  const info = useEngineState(selectInfo);
  const time = useEngineState(selectTime);
  const samples = useEngineState(selectSamples);
  const playing = useEngineState(selectPlaying);
  const [hover, setHover] = useState<number | null>(null);
  const resume = useRef(false);
  const duration = info?.duration ?? 0;
  const enabled = duration > 0;

  const timeAt = (event: PointerEvent<HTMLDivElement>) => {
    const box = event.currentTarget.getBoundingClientRect();
    const fraction = Math.min(Math.max((event.clientX - box.left) / box.width, 0), 1);
    return fraction * duration;
  };

  const down = (event: PointerEvent<HTMLDivElement>) => {
    if (!enabled || event.button !== 0) return;
    event.currentTarget.setPointerCapture(event.pointerId);
    event.currentTarget.focus();
    resume.current = playing;
    if (playing) engine.pause();
    engine.seek(timeAt(event));
  };

  const move = (event: PointerEvent<HTMLDivElement>) => {
    if (!enabled) return;
    const t = timeAt(event);
    if (event.currentTarget.hasPointerCapture(event.pointerId)) engine.seek(t);
    setHover(t);
  };

  const up = (event: PointerEvent<HTMLDivElement>) => {
    if (!event.currentTarget.hasPointerCapture(event.pointerId)) return;
    event.currentTarget.releasePointerCapture(event.pointerId);
    if (resume.current) engine.play();
    resume.current = false;
  };

  const progress = enabled ? Math.min(time / duration, 1) * 100 : 0;
  const hovered = hover !== null && curve ? sampleAt(samples, hover) : null;
  const sections = info?.sections ?? [];
  const current = sectionAt(sections, time);
  const hoveredSection = hover !== null ? sectionAt(sections, hover) : null;

  return (
    <div
      className={`timeline${enabled ? '' : ' is-disabled'}`}
      role="slider"
      tabIndex={enabled ? 0 : -1}
      aria-label="Timeline"
      aria-valuemin={0}
      aria-valuemax={duration}
      aria-valuenow={time}
      aria-valuetext={current ? `${formatSeconds(time)}, ${current.name}` : formatSeconds(time)}
      aria-disabled={!enabled}
      onPointerDown={down}
      onPointerMove={move}
      onPointerUp={up}
      onPointerCancel={up}
      onPointerLeave={() => setHover(null)}
    >
      {enabled && <Grid duration={duration} />}
      {curve && <Curve samples={samples} duration={duration} />}
      {info && info.duration > 0 && <Keyframes info={info} />}
      {info && info.duration > 0 && <CameraKeys info={info} />}
      {info && info.duration > 0 && sections.length > 0 && <Sections info={info} />}
      {enabled && <div className="timeline-progress" style={{ width: `${progress}%` }} />}
      {enabled && <div className="timeline-head" style={{ left: `${progress}%` }} />}
      {hover !== null && (
        <div className="timeline-hover" style={{ left: `${(hover / duration) * 100}%` }}>
          <span className="timeline-tip">
            {formatSeconds(hover)}
            {hoveredSection && ` · ${hoveredSection.name}`}
            {hovered !== null && ` · V ${formatValue(hovered)}`}
          </span>
        </div>
      )}
      {!enabled && <span className="timeline-empty">No timeline yet</span>}
    </div>
  );
}
