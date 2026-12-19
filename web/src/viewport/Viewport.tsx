import '../styles/icons.css';
import './viewport.css';
import { useEffect, useRef } from 'react';
import { insertAnnotation, removeAnnotations } from '../editors/luaCommands';
import { useEngine } from '../engine/react';
import { useColorMode } from '../theme/colorMode';
import { palettes } from '../theme/monokai';
import { NarrationOverlay } from '../narration/NarrationOverlay';
import { ParamsPanel } from './ParamsPanel';
import { RenderRegion } from './access/RenderRegion';
import { penColors } from './penColors';
import { RenderStatus } from './RenderStatus';

/** The Bevy viewport; its tools live in the Camera and Annotate menus. */
export function Viewport() {
  const engine = useEngine();
  const host = useRef<HTMLDivElement>(null);
  const mode = useColorMode();

  useEffect(() => engine.mount(host.current!), [engine]);

  // Strokes and labels drawn here become Lua in the script's `pipeline.annotate`.
  useEffect(() => {
    engine.setAnnotationSink((edit) => (edit.kind === 'add' ? insertAnnotation(edit.lines, edit.select) : removeAnnotations()));
    return () => engine.setAnnotationSink(null);
  }, [engine]);

  useEffect(() => {
    engine.setDark(mode === 'dark');
    // Keep the pen on the same palette entry when the palette changes.
    const other = palettes[mode === 'dark' ? 'light' : 'dark'];
    const name = penColors.find((key) => other[key] === engine.getState().pen.color);
    if (name) engine.setPen({ color: palettes[mode][name] });
  }, [engine, mode]);

  return (
    <div className="pl-viewport">
      <RenderRegion hostRef={host} className="pl-viewport-host" tools testId="render-region" />
      <RenderStatus fallback="Scripts still run: measurements and the timeline keep working." />
      <ParamsPanel />
      <NarrationOverlay />
    </div>
  );
}
