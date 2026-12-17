import { createPipelineEngine, type EngineOptions } from './engine';
import type { Engine } from './types';

export type * from './types';
export type { EngineOptions } from './engine';
export { createMockEngine } from './mock';

/** The single engine instance behind the playground. */
export function createEngine(options?: EngineOptions): Engine {
  return createPipelineEngine(options);
}
