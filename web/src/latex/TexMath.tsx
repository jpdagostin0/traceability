import { memo, useMemo } from 'react';
import { useThrottledFrame } from './frame';
import { renderTex, type Rendered } from './katex';
import { sceneMacros, usesScene } from './scene';

interface MathProps {
  tex: string;
  display: boolean;
  id?: string;
  /** What the author wrote, shown on errors when `tex` was rewritten for KaTeX. */
  source?: string;
}

function Output({ tex, display, id, source = tex, rendered }: MathProps & { rendered: Rendered }) {
  const Tag = display ? 'div' : 'span';
  if (rendered.error !== undefined) {
    return display ? (
      <div id={id} className="tex-math-error" role="note">
        <code>{source}</code>
        <span>{rendered.error}</span>
      </div>
    ) : (
      <span className="tex-math-error-inline" title={rendered.error}>
        {source}
      </span>
    );
  }
  return (
    <Tag id={id} className={display ? 'tex-display' : 'tex-inline'} dangerouslySetInnerHTML={{ __html: rendered.html }} />
  );
}

function StaticMath(props: MathProps) {
  const rendered = useMemo(() => renderTex(props.tex, props.display), [props.tex, props.display]);
  return <Output {...props} rendered={rendered} />;
}

/** Formulas using `\ptime` and friends re-render, throttled, as the frame changes; nothing else does. */
function SceneMath(props: MathProps) {
  const frame = useThrottledFrame();
  const rendered = useMemo(
    () => renderTex(props.tex, props.display, sceneMacros(frame)),
    [props.tex, props.display, frame],
  );
  return <Output {...props} rendered={rendered} />;
}

/** One formula of the typeset page. */
export const TexMath = memo(function TexMath(props: MathProps) {
  return usesScene(props.tex) ? <SceneMath {...props} /> : <StaticMath {...props} />;
});
