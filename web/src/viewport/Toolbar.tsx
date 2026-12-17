import type { Engine, Tool } from '../engine/types';
import type { Palette } from '../theme/monokai';

const tools: { tool: Exclude<Tool, 'orbit'>; icon: string; label: string }[] = [
  { tool: 'draw', icon: 'bi-pencil', label: 'Draw on the model: strokes are written into pipeline.annotate' },
  { tool: 'label', icon: 'bi-fonts', label: 'Place a label on the model: written into pipeline.annotate' },
];

/** Palette entries offered as pen colours. */
export const penColors = ['red', 'orange', 'yellow', 'green', 'cyan', 'purple', 'foreground'] as const satisfies readonly (keyof Palette)[];

interface ToolbarProps {
  engine: Engine;
  tool: Tool;
  penColor: string;
  palette: Palette;
}

/** The drawing tools floating over the top of the viewport. */
export function Toolbar({ engine, tool, penColor, palette }: ToolbarProps) {
  return (
    <div className="pl-viewport-toolbar pl-viewport-toolbar-top d-flex flex-wrap align-items-center gap-1 p-1">
      <div className="btn-group btn-group-sm" role="group" aria-label="Annotation tool">
        {tools.map(({ tool: value, icon, label }) => (
          <button
            key={value}
            type="button"
            className={`btn ${tool === value ? 'btn-primary' : 'btn-outline-secondary'}`}
            title={label}
            aria-label={label}
            aria-pressed={tool === value}
            // A second click on the active tool goes back to orbiting.
            onClick={() => engine.setTool(tool === value ? 'orbit' : value)}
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
      <div className="btn-group btn-group-sm" role="group" aria-label="Annotation actions">
        <button
          type="button"
          className="btn btn-outline-secondary"
          title="Remove the strokes and labels in pipeline.annotate (undo in the Lua editor brings them back)"
          aria-label="Clear annotations"
          onClick={() => engine.clearAnnotations()}
        >
          <i className="bi bi-eraser" />
        </button>
      </div>
    </div>
  );
}
