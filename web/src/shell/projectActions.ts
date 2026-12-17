import type { Engine } from '../engine/types';
import type { FileStore } from '../files/types';
import { decodeProjectFile, encodeProjectFile, projectExtension } from '../project/codec';
import { collectProject } from '../project/collect';
import { projectLibrary } from '../project/library';
import { applyProject } from '../project/open';
import { projectSession } from '../project/session';
import { defaultLatex, defaultLua } from './defaults';
import { download } from './download';
import { editorText } from './editorText';
import { slug } from './format';

/** Saves the work as `name`, over the saved project `id` when given, and makes it the current project. */
export async function saveProject(engine: Engine, store: FileStore, name: string, id?: string) {
  const saved = await projectLibrary.save(engine, store, name, id);
  projectSession.saved(saved.id, saved.name);
}

/** Starts over from the example project. */
export async function newProject(engine: Engine, store: FileStore) {
  await projectSession.replacing(async () => {
    editorText.latex.set(defaultLatex);
    editorText.lua.set(defaultLua);
    await store.replaceAll([]);
    engine.clearAnnotations();
  });
  projectSession.saved(null, null);
}

/** Downloads the whole project (texts, files, annotations, time, camera) as a `.trace` file. */
export async function exportProjectFile(engine: Engine, store: FileStore) {
  const project = await collectProject(engine, store, { files: true, annotations: true });
  const bytes = await encodeProjectFile(project);
  const name = projectSession.get().name ?? engine.getState().info?.title ?? 'project';
  download(`${slug(name) || 'project'}${projectExtension}`, new Blob([bytes as Uint8Array<ArrayBuffer>], { type: 'application/octet-stream' }));
}

/**
 * Replaces the work with the project in `file`, the way a share link or a
 * saved project opens. A file that cannot be read leaves the work untouched.
 */
export async function importProjectFile(engine: Engine, store: FileStore, file: Blob) {
  const project = await decodeProjectFile(new Uint8Array(await file.arrayBuffer()));
  await projectSession.replacing(() => applyProject(engine, store, project));
  // An imported project belongs to no saved one until it is saved.
  projectSession.detach();
}
