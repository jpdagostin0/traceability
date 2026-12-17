import { embedView } from '../editors/latexCommands';
import { useEngineState } from '../engine/react';
import type { Engine, EngineState, Tool } from '../engine/types';
import type { Palette } from '../theme/monokai';

const tools: { tool: Tool; icon: string; label: string }[] = [
  { tool: 'orbit', icon: 'bi-arrows-move', label: 'Orbit: drag to rotate, right-drag to pan, scroll to zoom' },
  { tool: 'draw', icon: 'bi-pencil', label: 'Draw on the model' },
  { tool: 'label', icon: 'bi-fonts', label: 'Place a label on the model' },
];

/** Palette entries offered as pen colours. */
export const penColors = ['red', 'orange', 'yellow', 'green', 'cyan', 'purple', 'foreground'] as const satisfies readonly (keyof Palette)[];

const selectCameraKnown = (s: EngineState) => s.camera !== null;

interface ToolbarProps {
  engine: Engine;
  tool: Tool;
  penColor: string;
  palette: Palette;
}

/** The compact tool strip floating over the viewport. */
export function Toolbar({ engine, tool, penColor, palette }: ToolbarProps) {
  // `captureView` returns null exactly until the view has reported a camera.
  const canCapture = useEngineState(selectCameraKnown);
  const embed = () => {
    const spec = engine.captureView();
    if (spec) embedView(spec);
  };
  return (
    <div className="pl-viewport-toolbar d-flex flex-wrap align-items-center gap-1 p-1">
      <div className="btn-group btn-group-sm" role="group" aria-label="Pointer tool">
        {tools.map(({ tool: value, icon, label }) => (
          <button
            key={value}
            type="button"
            className={`btn ${tool === value ? 'btn-primary' : 'btn-outline-secondary'}`}
            title={label}
            aria-label={label}
            aria-pressed={tool === value}
            onClick={() => engine.setTool(value)}
          >
            <i className={`bi ${icon}`} />
          </button>
        ))}
      </div>
      {tool !== 'orbit' && (
        <div className="pl-viewport-swatches d-flex align-items-center gap-1 px-1" role="group" aria-label="Pen colour">
          {penColors.map((name) => (
            <button
              key={name}
              type="button"
              className={`pl-viewport-swatch${palette[name] === penColor ? ' active' : ''}`}
              style={{ background: palette[name] }}
              title={name}
              aria-label={`Pen colour ${name}`}
              aria-pressed={palette[name] === penColor}
              onClick={() => engine.setPen({ color: palette[name] })}
            />
          ))}
        </div>
      )}
      <div className="btn-group btn-group-sm" role="group" aria-label="View actions">
        <button
          type="button"
          className="btn btn-outline-secondary"
          title="Clear your strokes and labels"
          aria-label="Clear annotations"
          onClick={() => engine.clearAnnotations()}
        >
          <i className="bi bi-eraser" />
        </button>
        <button
          type="button"
          className="btn btn-outline-secondary"
          title="Reset the camera"
          aria-label="Reset camera"
          onClick={() => engine.resetCamera()}
        >
          <i className="bi bi-bullseye" />
        </button>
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
