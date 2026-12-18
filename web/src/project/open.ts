import type { Engine, EngineState } from '../engine/types';
import type { FileStore } from '../files/types';
import { editorText } from '../shell/editorText';
import { backupOwner, clearBackup, fingerprint, loadBackup, saveBackup } from './backup';
import { decodePayload } from './codec';
import { forgetSharedPayload, sharedPayload, sharedStart } from './link';
import { projectSession } from './session';
import { ProjectError, type SharedProject } from './types';

/** What happened to the `?s=` payload at startup. */
export type OpenResult =
  | { kind: 'none' }
  | { kind: 'opened'; hasBackup: boolean }
  | { kind: 'failed'; message: string };

/**
 * Opens the project in the URL's `?s=` parameter, if any: backs up the local
 * work once per link, then replaces texts, files and annotations, and moves
 * the view once it is up. A bad payload leaves local work untouched.
 */
export async function openSharedProject(engine: Engine, store: FileStore): Promise<OpenResult> {
  const payload = sharedPayload();
  if (payload === null) return { kind: 'none' };

  let project: SharedProject;
  try {
    project = await decodePayload(payload);
    // A link's `t` picks where it opens, over the time the payload was made at.
    const start = sharedStart();
    if (start !== null) project = { ...project, time: start };
  } catch (error) {
    const message = error instanceof ProjectError ? error.message : 'The share link could not be opened.';
    console.error('share link:', error);
    return { kind: 'failed', message };
  }

  await store.ready;
  const id = fingerprint(payload);
  // A reload of the same link must not back up the shared project over the user's own work.
  let hasBackup = backupOwner() === id;
  if (!hasBackup) {
    try {
      await saveBackup({
        latex: editorText.latex.get(),
        lua: editorText.lua.get(),
        files: await store.snapshot(),
        replacedBy: id,
      });
      hasBackup = true;
    } catch (error) {
      console.error('share link: no backup', error);
    }
  }

  await applyProject(engine, store, project);
  return { kind: 'opened', hasBackup };
}

/** Replaces texts, files, annotations and parameter values with `project`'s and moves the view to its time and camera. */
export async function applyProject(engine: Engine, store: FileStore, project: SharedProject) {
  // Before the script reloads, so its first frame already uses them.
  engine.setParams(project.params);
  editorText.latex.set(project.latex);
  editorText.lua.set(project.lua);
  await store.replaceAll(project.files);
  engine.setAnnotations(project.annotations);
  void showWhenReady(engine, project);
}

// A script that fails to load still counts, so the playhead moves once it is fixed.
const scriptSettled = (state: EngineState) => state.info !== null || state.problem !== null;

/**
 * The view takes a camera only after reporting its own: a pose sent right at
 * `ready` is overwritten by the view's initial one.
 */
const viewSettled = (state: EngineState) =>
  state.status === 'failed' || state.status === 'unsupported' || (state.status === 'ready' && state.camera !== null);

/** How long the playhead waits for a view that started but has not reported a camera. */
const viewPatience = 4000;

/**
 * Moves the playhead and camera once the script has loaded and the view has
 * started (or failed to). Resolves once both have moved.
 */
export function showWhenReady(engine: Engine, project: Pick<SharedProject, 'time' | 'camera'>): Promise<void> {
  const seek = () => {
    engine.pause();
    engine.seek(project.time);
  };
  const apply = () => {
    if (project.camera && engine.getState().status === 'ready') {
      engine.showView({ time: project.time, camera: project.camera });
    } else {
      seek();
    }
  };
  let fallback: number | undefined;
  const check = () => {
    const state = engine.getState();
    if (!scriptSettled(state)) return false;
    if (viewSettled(state)) {
      window.clearTimeout(fallback);
      apply();
      return true;
    }
    // A view that never reports a camera must not hold the playhead back; the camera still follows if it does.
    fallback ??= window.setTimeout(seek, viewPatience);
    return false;
  };
  return new Promise((resolve) => {
    if (check()) {
      resolve();
      return;
    }
    const unsubscribe = engine.subscribe(() => {
      if (!check()) return;
      unsubscribe();
      resolve();
    });
  });
}

/**
 * Replaces the work with `project`, the way File > Import does: the
 * replacement is no edit, and the work then belongs to no saved project.
 */
export async function openProject(engine: Engine, store: FileStore, project: SharedProject) {
  await projectSession.replacing(() => applyProject(engine, store, project));
  projectSession.detach();
}

/** Puts back the work the shared project replaced and drops the link from the URL. */
export async function restorePreviousWork(engine: Engine, store: FileStore): Promise<boolean> {
  const backup = await loadBackup();
  if (!backup) return false;
  editorText.latex.set(backup.latex);
  editorText.lua.set(backup.lua);
  await store.replaceAll(backup.files);
  // Annotations are not kept across reloads, so the user had none of their own.
  engine.clearAnnotations();
  await clearBackup();
  forgetSharedPayload();
  return true;
}
