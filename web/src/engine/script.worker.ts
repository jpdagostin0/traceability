// The script stage in a Web Worker: ScriptRequest bytes in, ScriptResponse bytes out.
import init, { ScriptHost } from '../wasm/script/pipeline_script.js';
import { wasi } from './wasi';

/** Posted instead of a response when the module traps; the worker is unusable afterwards. */
export interface WorkerCrash {
  crash: string;
}

const scope = self as unknown as DedicatedWorkerGlobalScope;

const exports = await init();
// The WASI shim reads and writes through the module's linear memory.
wasi.inst = { exports } as unknown as typeof wasi.inst;
const host = new ScriptHost();

scope.onmessage = (event: MessageEvent<Uint8Array>) => {
  try {
    const response = host.handle(event.data);
    scope.postMessage(response, [response.buffer]);
  } catch (error) {
    scope.postMessage({ crash: String(error) } satisfies WorkerCrash);
  }
};
scope.postMessage('ready');
