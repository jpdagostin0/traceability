import type { Annotations, Engine, ParamValues, ProjectFile, Tool, ViewSpec } from '../engine/types';
import type { FileStore } from '../files/types';
import { editorText } from '../shell/editorText';
import { showWhenReady } from './open';
import { projectSession } from './session';

/** A scene shown in place of the playground's script; `key` identifies it. */
export interface LeasedScene {
  key: string;
  lua: string;
  files: ProjectFile[];
}

/** What the playground had in the engine before a lease took it. */
interface Saved {
  tool: Tool;
  annotations: Annotations;
  view: ViewSpec | null;
  params: ParamValues;
}

/** How long a scene may take to load and show its first frame. */
const loadPatience = 20000;

const noAnnotations: Annotations = { strokes: [], labels: [] };

let saved: Saved | null = null;
/** Whether `restore` puts the playground's annotations and view back. */
let restoreView = true;
let shown: { key: string; ready: Promise<void> } | null = null;

/** Resolves once the script loaded last has evaluated a frame, which only the newest load does. */
function firstFrame(engine: Engine): Promise<void> {
  const before = engine.getState().frame;
  return new Promise((resolve, reject) => {
    const timer = window.setTimeout(() => {
      unsubscribe();
      const problem = engine.getState().problem;
      reject(new Error(problem ? problem.message : 'The scene did not load in time.'));
    }, loadPatience);
    const unsubscribe = engine.subscribe(() => {
      const { frame, info } = engine.getState();
      if (frame === before || frame === null || info === null) return;
      window.clearTimeout(timer);
      unsubscribe();
      resolve();
    });
  });
}

/**
 * Lends the shared engine to pages that show their own scenes (the demos)
 * without touching the playground's work. The editors' texts and the project
 * files stay where they are; while the lease is held the playground stops
 * sending its script and files to the engine (`active`), and `release` sends
 * them again and puts back the tool, the session annotations and the view.
 */
export const engineLease = {
  /** Whether a page other than the playground holds the engine. */
  active: () => saved !== null,

  /** Takes the engine from the playground; a no-op while held. */
  acquire(engine: Engine) {
    if (saved) return;
    engine.pause();
    saved = { tool: engine.getState().tool, annotations: engine.getAnnotations(), view: engine.captureView(), params: engine.getState().params };
    restoreView = true;
    // Drawing tools would write into the playground's script.
    engine.setTool('orbit');
    void projectSession.replacing(async () => engine.setAnnotations(noAnnotations));
  },

  /**
   * Shows `scene` from its start, unless it is already shown. Resolves once
   * it has loaded and rendered a frame; rejects when it fails to.
   */
  show(engine: Engine, scene: LeasedScene): Promise<void> {
    engineLease.acquire(engine);
    if (shown?.key === scene.key) return shown.ready;
    engine.pause();
    engine.seek(0);
    // Every scene opens with its own defaults.
    engine.setParams({});
    const ready = firstFrame(engine);
    // In this order every load runs the new source, so `info` never belongs to the old one.
    engine.setSource(scene.lua);
    engine.setFiles(scene.files);
    shown = { key: scene.key, ready };
    return ready;
  },

  /** The key of the scene on show, or null. */
  shown: () => shown?.key ?? null,

  /** The playground's work was replaced (a chapter opened as a project): `release` must not restore the old view. */
  handOver() {
    restoreView = false;
  },

  /** Gives the engine back to the playground: its script, files, tool, annotations, view and parameter values. */
  async release(engine: Engine, store: FileStore) {
    if (!saved) return;
    const previous = saved;
    saved = null;
    shown = null;
    engine.pause();
    engine.setTool(previous.tool);
    engine.setParams(restoreView ? previous.params : {});
    if (restoreView) await projectSession.replacing(async () => engine.setAnnotations(previous.annotations));
    const files = await store.snapshot();
    // Taken again while the files were read: the new holder owns the engine now.
    if (saved) return;
    engine.setSource(editorText.lua.get());
    engine.setFiles(files);
    if (restoreView && previous.view) void showWhenReady(engine, previous.view);
  },
};
