import { useEffect, useRef } from 'react';
import { useEngine } from '../engine/react';
import { useProject } from '../project/context';
import { engineLease } from '../project/lease';
import { projectSession } from '../project/session';
import { BottomBar } from './BottomBar';
import { HistoryDialog } from './HistoryDialog';
import { startHistory } from './historyRecorder';
import { editorText } from './editorText';
import type { Layout, PanelId } from './layout';
import { useStoredText } from './storage';
import { usePlaybackKeys } from './usePlaybackKeys';
import { Workspace } from './Workspace';

/** How long (ms) the script must stay unchanged before it is sent to the engine. */
const sourceDelay = 300;

/**
 * Sends the script to the engine once it has stopped changing for
 * `sourceDelay`, and right away at startup; not while another page holds
 * the engine, which sends it back when done.
 */
function useScriptSource(source: string) {
  const engine = useEngine();
  const loaded = useRef(false);
  useEffect(() => {
    const timer = window.setTimeout(
      () => {
        loaded.current = true;
        if (!engineLease.active()) engine.setSource(source);
      },
      loaded.current ? sourceDelay : 0,
    );
    return () => window.clearTimeout(timer);
  }, [engine, source]);
}

/**
 * Counts edits against the saved project (a share link's project belongs to
 * no saved one) and keeps the revision history of the texts and files.
 */
function useProjectTracking() {
  const engine = useEngine();
  const { store, opened } = useProject();
  useEffect(() => {
    if (opened.kind === 'opened') projectSession.detach();
    projectSession.track(engine, store);
    startHistory(store);
  }, [engine, store, opened]);
}

/** Props of `Playground`: whether it is hidden and the mosaic layout it shows. */
export interface PlaygroundProps {
  hidden: boolean;
  layout: Layout;
  onLayoutChange: (layout: Layout | null) => void;
  onLayoutRelease: (layout: Layout | null) => void;
  onToggleTile: (id: PanelId) => void;
  onResetLayout: () => void;
}

/**
 * The editors, outputs and timeline. It stays mounted while another page is
 * shown so the viewport and editors keep their state.
 */
export function Playground({ hidden, layout, onLayoutChange, onLayoutRelease, onToggleTile, onResetLayout }: PlaygroundProps) {
  const [latex, setLatex] = useStoredText(editorText.latex);
  const [lua, setLua] = useStoredText(editorText.lua);
  useScriptSource(lua);
  usePlaybackKeys(!hidden);
  useProjectTracking();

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
      <BottomBar layout={layout} onToggleTile={onToggleTile} onResetLayout={onResetLayout} />
      <HistoryDialog />
    </main>
  );
}
