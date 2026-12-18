import type { Annotations, CameraPose, ParamValues, ProjectFile } from '../engine/types';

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
  /** Scene parameter values; parameters left out take the script's defaults. */
  params: ParamValues;
}

/** The newest `Project.version` this build understands. */
export const projectVersion = 1;

/** A share payload that cannot be opened; `message` is meant for the user. */
export class ProjectError extends Error {
  override name = 'ProjectError';
}
