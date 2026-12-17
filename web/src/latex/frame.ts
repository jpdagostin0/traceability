import { useSyncExternalStore } from 'react';
import { useEngine } from '../engine/react';
import type { Engine, FrameStats } from '../engine/types';

/** How often formulas bound to the scene are re-rendered while the timeline plays. */
const interval = 100;

interface FrameSource {
  subscribe(listener: () => void): () => void;
  get(): FrameStats | null;
}

/** The engine's current frame, throttled with a trailing update so the last value always lands. */
function createFrameSource(engine: Engine): FrameSource {
  const listeners = new Set<() => void>();
  let current = engine.getState().frame;
  let detach: (() => void) | null = null;
  let timer = 0;
  let last = 0;

  const flush = () => {
    timer = 0;
    last = performance.now();
    const next = engine.getState().frame;
    if (next === current) return;
    current = next;
    listeners.forEach((listener) => listener());
  };

  const changed = () => {
    if (timer || engine.getState().frame === current) return;
    const wait = interval - (performance.now() - last);
    if (wait <= 0) flush();
    else timer = window.setTimeout(flush, wait);
  };

  return {
    get: () => (detach ? current : (current = engine.getState().frame)),
    subscribe(listener) {
      listeners.add(listener);
      detach ??= engine.subscribe(changed);
      return () => {
        listeners.delete(listener);
        if (listeners.size > 0) return;
        detach?.();
        detach = null;
        window.clearTimeout(timer);
        timer = 0;
      };
    },
  };
}

const sources = new WeakMap<Engine, FrameSource>();

/** The frame on screen, updated at most every 100 ms. */
export function useThrottledFrame(): FrameStats | null {
  const engine = useEngine();
  let source = sources.get(engine);
  if (!source) {
    source = createFrameSource(engine);
    sources.set(engine, source);
  }
  return useSyncExternalStore(source.subscribe, source.get);
}
