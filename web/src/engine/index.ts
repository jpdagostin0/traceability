import { createMockEngine } from './mock';
import type { Engine } from './types';

export type * from './types';

/** The single engine instance behind the playground. */
export function createEngine(): Engine {
  return createMockEngine();
}
