import { createContext, useContext, useSyncExternalStore, type ReactNode } from 'react';
import type { Engine, EngineState } from './types';

const EngineContext = createContext<Engine | null>(null);

export function EngineProvider({ engine, children }: { engine: Engine; children: ReactNode }) {
  return <EngineContext value={engine}>{children}</EngineContext>;
}

export function useEngine(): Engine {
  const engine = useContext(EngineContext);
  if (!engine) throw new Error('useEngine must be used inside an EngineProvider');
  return engine;
}

/** Subscribes to a slice of the engine state. Keep `select` referentially stable per value. */
export function useEngineState<T>(select: (state: EngineState) => T): T {
  const engine = useEngine();
  return useSyncExternalStore(engine.subscribe, () => select(engine.getState()));
}
