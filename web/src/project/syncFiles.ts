import type { Engine } from '../engine/types';
import type { FileStore } from '../files/types';

/**
 * Hands the store's files to the engine now and after every change, so
 * scripts see them through `require` and `pipeline.fs`. Returns an unsubscribe.
 */
export function syncEngineFiles(engine: Engine, store: FileStore): () => void {
  let latest = 0;
  const push = async () => {
    const turn = ++latest;
    const files = await store.snapshot();
    // Snapshots may resolve out of order; only the newest one counts.
    if (turn === latest) engine.setFiles(files);
  };
  void store.ready.then(push);
  return store.subscribe(() => void push());
}
