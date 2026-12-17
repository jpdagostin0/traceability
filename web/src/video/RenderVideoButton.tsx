import { useState } from 'react';
import { useEngineState } from '../engine/react';
import type { EngineState } from '../engine/types';
import '../styles/video.css';
import { VideoDialog } from './VideoDialog';

const selectReady = (s: EngineState) => s.status === 'ready' && s.frame !== null && s.camera !== null;
const selectInfo = (s: EngineState) => s.info;

/** Opens the dialog that renders the timeline, as seen in the viewport, to a video file. */
export function RenderVideoButton() {
  const ready = useEngineState(selectReady);
  const info = useEngineState(selectInfo);
  const [open, setOpen] = useState(false);

  return (
    <>
      <button
        type="button"
        className="btn btn-outline-secondary btn-export"
        onClick={() => setOpen(true)}
        disabled={!ready || !info}
        title="Render the timeline, as seen in the viewport, to a video file"
      >
        <i className="bi bi-film" aria-hidden />
        <span className="btn-export-label">Render video</span>
      </button>
      {open && info && <VideoDialog info={info} onClose={() => setOpen(false)} />}
    </>
  );
}
