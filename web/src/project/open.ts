import type { Engine, EngineState } from '../engine/types';
import type { FileStore } from '../files/types';
import { editorText } from '../shell/editorText';
import { backupOwner, clearBackup, fingerprint, loadBackup, saveBackup } from './backup';
import { decodePayload } from './codec';
import { forgetSharedPayload, sharedPayload } from './link';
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

  editorText.latex.set(project.latex);
  editorText.lua.set(project.lua);
  await store.replaceAll(project.files);
  engine.setAnnotations(project.annotations);
  showWhenReady(engine, project);
  return { kind: 'opened', hasBackup };
}

// A script that fails to load still counts, so the playhead moves once it is fixed.
const settled = (state: EngineState) => (state.info !== null || state.problem !== null) && state.status !== 'loading';

/** Moves the playhead and camera once the script has loaded and the view has started (or failed to). */
function showWhenReady(engine: Engine, project: SharedProject) {
  const apply = () => {
    const state = engine.getState();
    if (project.camera && state.status === 'ready') {
      engine.showView({ time: project.time, camera: project.camera });
    } else {
      engine.pause();
      engine.seek(project.time);
    }
  };
  if (settled(engine.getState())) return apply();
  const unsubscribe = engine.subscribe(() => {
    if (!settled(engine.getState())) return;
    unsubscribe();
    apply();
  });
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
