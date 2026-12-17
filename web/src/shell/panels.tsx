import { memo, useMemo } from 'react';
import { LatexEditor } from '../editors/LatexEditor';
import { LuaEditor } from '../editors/LuaEditor';
import { useEngineState } from '../engine/react';
import type { EngineState } from '../engine/types';
import { Typeset } from '../latex/Typeset';
import { Viewport } from '../viewport/Viewport';
import { Console } from './Console';

// Each panel is memoised: the mosaic re-renders every tile on each resize
// step, and the panels only need to when their own props change.

interface SourceProps {
  value: string;
  onChange: (value: string) => void;
}

const selectProblem = (s: EngineState) => s.problem;

export const LatexPanel = memo(function LatexPanel({ value, onChange }: SourceProps) {
  return (
    <div className="panel panel-editor">
      <LatexEditor value={value} onChange={onChange} />
    </div>
  );
});

export const LuaPanel = memo(function LuaPanel({ value, onChange }: SourceProps) {
  const problem = useEngineState(selectProblem);
  const problems = useMemo(() => (problem ? [problem] : []), [problem]);
  return (
    <div className="panel panel-lua">
      <div className="panel-editor">
        <LuaEditor value={value} onChange={onChange} problems={problems} />
      </div>
      <Console />
    </div>
  );
});

export const TypesetPanel = memo(function TypesetPanel({ source }: { source: string }) {
  return (
    <div className="panel">
      <Typeset source={source} />
    </div>
  );
});

export const ViewportPanel = memo(function ViewportPanel() {
  return (
    <div className="panel panel-viewport">
      <Viewport />
    </div>
  );
});
