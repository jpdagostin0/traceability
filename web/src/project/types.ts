import type { Annotations, CameraPose, ProjectFile } from '../engine/types';

/** Everything a share link carries, as `schema/project.fbs` `Project`. */
export interface SharedProject {
  latex: string;
  lua: string;
  files: ProjectFile[];
  annotations: Annotations;
  /** Seconds. */
  time: number;
  /** Null when the view never reported a camera. */
  camera: CameraPose | null;
}

/** The newest `Project.version` this build understands. */
export const projectVersion = 1;

/** A share payload that cannot be opened; `message` is meant for the user. */
export class ProjectError extends Error {
  override name = 'ProjectError';
}
