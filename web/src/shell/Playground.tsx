import { useEffect, useRef } from 'react';
import { useEngine } from '../engine/react';
import { BottomBar } from './BottomBar';
import { defaultLatex, defaultLua, storageKeys } from './defaults';
import type { Layout } from './layout';
import { useStoredText } from './storage';
import { usePlaybackKeys } from './usePlaybackKeys';
import { Workspace } from './Workspace';

/** Sends the script to the engine once it has stopped changing for a moment, and right away at startup. */
function useScriptSource(source: string) {
  const engine = useEngine();
  const loaded = useRef(false);
  useEffect(() => {
    const timer = window.setTimeout(
      () => {
        loaded.current = true;
        engine.setSource(source);
      },
      loaded.current ? 300 : 0,
    );
    return () => window.clearTimeout(timer);
  }, [engine, source]);
}

export interface PlaygroundProps {
  hidden: boolean;
  layout: Layout;
  onLayoutChange: (layout: Layout | null) => void;
  onLayoutRelease: (layout: Layout | null) => void;
}

/**
 * The editors, outputs and timeline. It stays mounted while another page is
 * shown so the viewport and editors keep their state.
 */
export function Playground({ hidden, layout, onLayoutChange, onLayoutRelease }: PlaygroundProps) {
  const [latex, setLatex] = useStoredText(storageKeys.latex, defaultLatex);
  const [lua, setLua] = useStoredText(storageKeys.lua, defaultLua);
  useScriptSource(lua);
  usePlaybackKeys(!hidden);

  return (
    <main className="playground" hidden={hidden}>
      <div className="workspace">
        <Workspace
          layout={layout}
          onChange={onLayoutChange}
          onRelease={onLayoutRelease}
          latex={latex}
          setLatex={setLatex}
          lua={lua}
          setLua={setLua}
        />
      </div>
      <BottomBar />
    </main>
  );
}
