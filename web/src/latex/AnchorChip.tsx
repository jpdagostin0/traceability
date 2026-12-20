import { createContext, useContext } from 'react';
import { useEngine, useEngineState } from '../engine/react';
import type { EngineState } from '../engine/types';
import { anchorTime, clock, type AnchorSpec } from './anchors';

/** What clicking a time chip does; the Textbooks reader also resumes following the video. */
export const AnchorSeek = createContext<((time: number) => void) | null>(null);

const selectSections = (s: EngineState) => s.info?.sections;

/**
 * `\at{seconds}` / `\atsection{name}`: a small chip with the scene time its
 * passage belongs to; clicking it moves the scene there.
 */
export function AnchorChip({ time, section, occurrence, raw }: { time?: string; section?: string; occurrence?: string; raw: string }) {
  const engine = useEngine();
  const seekOverride = useContext(AnchorSeek);
  const sections = useEngineState(selectSections);
  const spec: AnchorSpec | null =
    time !== undefined ? { time: Number(time) } : section !== undefined ? { section, occurrence: occurrence ? Number(occurrence) : undefined } : null;
  const at = spec && sections ? anchorTime(spec, sections) : spec?.time ?? null;
  const known = at !== null;
  const label = known ? clock(at) : '?';
  const title = !spec
    ? `Unreadable anchor ${raw}`
    : !known
      ? sections
        ? `No timeline section named “${section}”`
        : 'Waiting for the scene'
      : section !== undefined
        ? `Play from ${label}: ${section}`
        : `Play from ${label}`;
  return (
    <button
      type="button"
      className={`tex-at${known ? '' : ' is-unknown'}`}
      data-at-time={time}
      data-at-section={section}
      data-at-occurrence={occurrence}
      title={title}
      aria-label={title}
      disabled={!known}
      onClick={() => {
        if (at === null) return;
        if (seekOverride) seekOverride(at);
        else engine.seek(at);
      }}
    >
      <i className="bi bi-play-fill" aria-hidden />
      {label}
    </button>
  );
}
