import { createContext, useContext, useSyncExternalStore, type ReactNode } from 'react';
import type { Engine, EngineState } from './types';

const EngineContext = createContext<Engine | null>(null);

/** Makes `engine` available to `useEngine` and `useEngineState` below. */
export function EngineProvider({ engine, children }: { engine: Engine; children: ReactNode }) {
  return <EngineContext value={engine}>{children}</EngineContext>;
}

/** The engine of the nearest `EngineProvider`. */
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
