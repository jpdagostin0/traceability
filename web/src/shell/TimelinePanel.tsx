import { memo, useMemo, type PointerEvent } from 'react';
import { useEngine, useEngineState } from '../engine/react';
import type { Easing, EngineState, Track } from '../engine/types';
import { formatSeconds, formatValue } from './format';
import '../styles/timeline-panel.css';

const selectInfo = (s: EngineState) => s.info;
const selectTime = (s: EngineState) => s.time;
const selectSamples = (s: EngineState) => s.samples;

const width = 1000;
const height = 100;
/** Points per track curve. */
const resolution = 200;
const colors = ['orange', 'cyan', 'purple', 'yellow', 'red'];

const eased: Record<Easing, (s: number) => number> = {
  linear: (s) => s,
  step: (s) => (s >= 1 ? 1 : 0),
  smooth: (s) => s * s * (3 - 2 * s),
  in: (s) => s * s,
  out: (s) => 1 - (1 - s) * (1 - s),
};

/** A track's value at `time`, as the script stage computes it (crates/script/src/timeline.rs). */
export function trackValue(track: Track, time: number): number {
  const keys = track.keyframes;
  const next = keys.findIndex((k) => k.time > time);
  if (next === -1) return keys[keys.length - 1]?.value ?? 0;
  if (next === 0) return keys[0].value;
  const from = keys[next - 1];
  const to = keys[next];
  return from.value + (to.value - from.value) * eased[to.easing]((time - from.time) / (to.time - from.time));
}

/** `values` over `times` as an SVG path in the 1000 x 100 box, each curve scaled to its own range. */
function path(times: ArrayLike<number>, values: ArrayLike<number>, duration: number): string | null {
  let min = Infinity;
  let max = -Infinity;
  for (let i = 0; i < values.length; i++) {
    if (!Number.isFinite(values[i])) continue;
    min = Math.min(min, values[i]);
    max = Math.max(max, values[i]);
  }
  if (!Number.isFinite(min) || duration <= 0) return null;
  const span = max - min || 1;
  const points = Array.from({ length: times.length }, (_, i) => {
    const y = max === min ? height / 2 : height - 8 - ((values[i] - min) / span) * (height - 16);
    return `${((times[i] / duration) * width).toFixed(1)},${y.toFixed(1)}`;
  });
  return `M${points.join('L')}`;
}

const Curves = memo(function Curves({ state }: { state: Pick<EngineState, 'info' | 'samples'> }) {
  const { info, samples } = state;
  const curves = useMemo(() => {
    if (!info) return [];
    const duration = info.duration;
    const times = Array.from({ length: resolution + 1 }, (_, i) => (i / resolution) * duration);
    const out = info.tracks.map((track, i) => ({
      name: `${track.name}${track.unit ? ` (${track.unit})` : ''}`,
      color: colors[i % colors.length],
      d: path(times, times.map((t) => trackValue(track, t)), duration),
    }));
    if (samples) {
      out.unshift(
        { name: 'volume', color: 'green', d: path(samples.times, samples.volumes, duration) },
        { name: 'area', color: 'comment', d: path(samples.times, samples.areas, duration) },
      );
    }
    return out;
  }, [info, samples]);
  return (
    <>
      <svg className="timeline-panel-chart" viewBox={`0 0 ${width} ${height}`} preserveAspectRatio="none" aria-hidden>
        {curves.map((curve) => curve.d && <path key={curve.name} d={curve.d} style={{ stroke: `var(--mk-${curve.color})` }} />)}
      </svg>
      <ul className="timeline-panel-legend">
        {curves.map((curve) => (
          <li key={curve.name} style={{ color: `var(--mk-${curve.color}-text)` }}>
            {curve.name}
          </li>
        ))}
        {info && info.camera.length > 0 && <li className="timeline-panel-camera-legend">camera keyframes</li>}
      </ul>
    </>
  );
});

/**
 * The Timeline tile: every track, the volume and the area over the whole
 * timeline (each scaled to its own range), the camera keyframes and the
 * playhead. Clicking or dragging seeks.
 */
export function TimelinePanel() {
  const engine = useEngine();
  const info = useEngineState(selectInfo);
  const time = useEngineState(selectTime);
  const samples = useEngineState(selectSamples);
  const state = useMemo(() => ({ info, samples }), [info, samples]);
  const duration = info?.duration ?? 0;

  const seek = (event: PointerEvent<HTMLDivElement>) => {
    const box = event.currentTarget.getBoundingClientRect();
    engine.pause();
    engine.seek(Math.min(Math.max((event.clientX - box.left) / box.width, 0), 1) * duration);
  };

  if (!info || duration <= 0) return <div className="panel timeline-panel timeline-panel-empty">No timeline yet</div>;
  return (
    <div className="panel timeline-panel">
      <div
        className="timeline-panel-plot"
        onPointerDown={(event) => {
          event.currentTarget.setPointerCapture(event.pointerId);
          seek(event);
        }}
        onPointerMove={(event) => event.currentTarget.hasPointerCapture(event.pointerId) && seek(event)}
      >
        <Curves state={state} />
        {info.camera.map((key) => (
          <span
            key={key.time}
            className="timeline-panel-camera"
            style={{ left: `${(key.time / duration) * 100}%` }}
            title={`Camera keyframe at ${formatSeconds(key.time)}`}
          />
        ))}
        <div className="timeline-panel-head" style={{ left: `${(Math.min(time, duration) / duration) * 100}%` }} />
      </div>
      <div className="timeline-panel-axis">
        <span>0 s</span>
        <span>
          {formatSeconds(time)} · {info.tracks.map((t) => `${t.name} ${formatValue(trackValue(t, time))}`).join(' · ')}
        </span>
        <span>{formatSeconds(duration)}</span>
      </div>
    </div>
  );
}
