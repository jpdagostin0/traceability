import { createContext, useContext, type ReactNode } from 'react';
import type { FileStore } from '../files/types';
import type { OpenResult } from './open';

/** The project's file store and what became of the startup share link. */
export interface ProjectContextValue {
  store: FileStore;
  opened: OpenResult;
}

const ProjectContext = createContext<ProjectContextValue | null>(null);

/** Makes the project available to `useProject` below it. */
export function ProjectProvider({ value, children }: { value: ProjectContextValue; children: ReactNode }) {
  return <ProjectContext value={value}>{children}</ProjectContext>;
}

/** The project of the nearest `ProjectProvider`. */
export function useProject(): ProjectContextValue {
  const project = useContext(ProjectContext);
  if (!project) throw new Error('useProject must be used inside a ProjectProvider');
  return project;
}
