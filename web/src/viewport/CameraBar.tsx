import { embedView } from '../editors/latexCommands';
import { useEngineState } from '../engine/react';
import type { CameraView, Engine, EngineState, Tool } from '../engine/types';

const presets: { view: CameraView; label: string; text: string }[] = [
  { view: 'front', label: 'Front view', text: 'F' },
  { view: 'right', label: 'Side view (from the right)', text: 'S' },
  { view: 'top', label: 'Top view', text: 'T' },
  { view: 'iso', label: 'Isometric view', text: 'Iso' },
];

const selectCameraKnown = (s: EngineState) => s.camera !== null;

interface CameraBarProps {
  engine: Engine;
  tool: Tool;
}

/** Camera controls along the bottom of the viewport. */
export function CameraBar({ engine, tool }: CameraBarProps) {
  // `captureView` returns null exactly until the view has reported a camera.
  const canCapture = useEngineState(selectCameraKnown);
  const embed = () => {
    const spec = engine.captureView();
    if (spec) embedView(spec);
  };
  const orbitLabel = 'Orbit: drag to rotate, right-drag to pan, scroll to zoom';
  return (
    <div className="pl-viewport-toolbar pl-viewport-toolbar-bottom d-flex flex-wrap align-items-center gap-1 p-1" aria-label="Camera">
      <div className="btn-group btn-group-sm" role="group" aria-label="Camera actions">
        <button
          type="button"
          className={`btn ${tool === 'orbit' ? 'btn-primary' : 'btn-outline-secondary'}`}
          title={orbitLabel}
          aria-label={orbitLabel}
          aria-pressed={tool === 'orbit'}
          onClick={() => engine.setTool('orbit')}
        >
          <i className="bi bi-arrows-move" />
        </button>
        <button
          type="button"
          className="btn btn-outline-secondary"
          title="Reset the camera"
          aria-label="Reset camera"
          onClick={() => engine.setCameraView('reset')}
        >
          <i className="bi bi-bullseye" />
        </button>
        <button
          type="button"
          className="btn btn-outline-secondary"
          title="Fit the model in view, keeping the angle"
          aria-label="Fit to view"
          onClick={() => engine.setCameraView('fit')}
        >
          <i className="bi bi-fullscreen" />
        </button>
      </div>
      <div className="btn-group btn-group-sm" role="group" aria-label="View presets">
        {presets.map(({ view, label, text }) => (
          <button
            key={view}
            type="button"
            className="btn btn-outline-secondary pl-viewport-preset"
            title={label}
            aria-label={label}
            onClick={() => engine.setCameraView(view)}
          >
            {text}
          </button>
        ))}
      </div>
      <div className="btn-group btn-group-sm ms-auto" role="group" aria-label="View actions">
        <button
          type="button"
          className="btn btn-outline-secondary"
          title="Embed this view in the document"
          aria-label="Embed this view in the document"
          onClick={embed}
          disabled={!canCapture}
        >
          <i className="bi bi-camera" />
        </button>
      </div>
    </div>
  );
}
