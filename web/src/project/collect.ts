import type { Engine } from '../engine/types';
import type { FileStore } from '../files/types';
import { editorText } from '../shell/editorText';
import type { SharedProject } from './types';

/** What a share link leaves out. */
export interface ShareOptions {
  files: boolean;
  annotations: boolean;
}

/** The project as it is now: editor texts, files, annotations, time, camera and scene parameters. */
export async function collectProject(engine: Engine, store: FileStore, options: ShareOptions): Promise<SharedProject> {
  const view = engine.captureView();
  return {
    latex: editorText.latex.get(),
    lua: editorText.lua.get(),
    files: options.files ? await store.snapshot() : [],
    annotations: options.annotations ? engine.getAnnotations() : { strokes: [], labels: [] },
    time: view?.time ?? engine.getState().time,
    camera: view?.camera ?? null,
    params: engine.getState().params,
  };
}
