import { useEffect, useRef } from 'react';
import { useEngine } from '../engine/react';
import { fileStore } from '../files';

/**
 * Gives the engine the project files once the store is ready and again,
 * debounced, after each change.
 *
 * `Engine.setFiles` only reloads the last script that loaded successfully,
 * so a script that failed because a file was missing (always the case at
 * startup, before the store is ready) is sent again as `lua`.
 */
export function useEngineFiles(lua: string) {
  const engine = useEngine();
  const source = useRef(lua);
  source.current = lua;

  useEffect(() => {
    let timer = 0;
    let live = true;
    const send = async () => {
      const files = await fileStore.snapshot();
      if (!live) return;
      const failed = engine.getState().problem !== null;
      engine.setFiles(files);
      if (failed) engine.setSource(source.current);
    };
    void fileStore.ready.then(send, (error: unknown) => console.error('project files unavailable', error));
    const unsubscribe = fileStore.subscribe(() => {
      window.clearTimeout(timer);
      timer = window.setTimeout(() => void send(), 200);
    });
    return () => {
      live = false;
      window.clearTimeout(timer);
      unsubscribe();
    };
  }, [engine]);
}
