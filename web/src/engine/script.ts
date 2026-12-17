// Talks to the script worker: one request at a time, matched by id, with a
// watchdog that replaces the worker when a script does not return.
import { encodeRequest, readResponse, type ScriptCall } from './messages';
import type { WorkerCrash } from './script.worker';
import type { ScriptResponse } from '../proto/pipeline';

/** Why a request got no response from the script. */
export class ScriptFailure extends Error {
  constructor(
    message: string,
    /** True when the worker was replaced and lost the loaded script. */
    readonly restarted: boolean,
  ) {
    super(message);
  }
}

interface Pending {
  id: number;
  call: ScriptCall;
  resolve: (response: { bytes: Uint8Array; response: ScriptResponse }) => void;
  reject: (error: ScriptFailure) => void;
}

export interface ScriptClientOptions {
  /** Creates a fresh worker, at start and after every restart. */
  spawn: () => Worker;
  /** Milliseconds a request may run before the worker is replaced. */
  timeout: number;
}

/** The worker running the real script stage (`script.worker.ts`). */
export function spawnScriptWorker(): Worker {
  return new Worker(new URL('./script.worker.ts', import.meta.url), { type: 'module' });
}

/** Sends script requests to the worker one at a time and restarts it when it hangs or crashes. */
export class ScriptClient {
  private worker: Worker | null = null;
  private ready = false;
  private queue: Pending[] = [];
  private active: Pending | null = null;
  private watchdog = 0;
  private nextId = 1;
  /** Set when the worker could not start; later requests fail immediately. */
  private failure: string | null = null;

  constructor(private readonly options: ScriptClientOptions) {
    this.start();
  }

  /** Sends a request once the worker is free. Rejects with `ScriptFailure`. */
  request(call: ScriptCall): Promise<{ bytes: Uint8Array; response: ScriptResponse }> {
    return new Promise((resolve, reject) => {
      if (this.failure) return reject(new ScriptFailure(this.failure, false));
      this.queue.push({ id: this.nextId++, call, resolve, reject });
      this.pump();
    });
  }

  /** Drops queued requests that have not been sent yet. */
  cancelQueued(match: (call: ScriptCall) => boolean) {
    this.queue = this.queue.filter((pending) => {
      if (!match(pending.call)) return true;
      pending.reject(new ScriptFailure('cancelled', false));
      return false;
    });
  }

  private start() {
    const worker = this.options.spawn();
    this.worker = worker;
    this.ready = false;
    worker.onmessage = (event: MessageEvent<Uint8Array | 'ready' | WorkerCrash>) => {
      if (worker !== this.worker) return;
      const data = event.data;
      if (data === 'ready') {
        this.ready = true;
        this.pump();
      } else if (data instanceof Uint8Array) {
        this.receive(data);
      } else {
        this.restart(`The script stage crashed: ${data.crash}`);
      }
    };
    worker.onerror = (event) => {
      if (worker !== this.worker) return;
      event.preventDefault();
      this.fail(`The script stage failed to start: ${event.message || 'unknown error'}`);
    };
  }

  private pump() {
    if (!this.ready || this.active || this.queue.length === 0) return;
    const next = this.queue.shift()!;
    this.active = next;
    this.worker!.postMessage(encodeRequest(next.id, next.call));
    this.watchdog = window.setTimeout(
      () => this.restart(`The script did not return within ${this.options.timeout / 1000} s and was stopped.`),
      this.options.timeout,
    );
  }

  private receive(bytes: Uint8Array) {
    const active = this.active;
    const response = readResponse(bytes);
    if (!active || response.id() !== active.id) return;
    clearTimeout(this.watchdog);
    this.active = null;
    active.resolve({ bytes, response });
    this.pump();
  }

  /** Replaces a worker that is stuck or broken; the request it was running fails. */
  private restart(message: string) {
    clearTimeout(this.watchdog);
    this.worker?.terminate();
    const active = this.active;
    this.active = null;
    this.start();
    active?.reject(new ScriptFailure(message, true));
  }

  /** The worker cannot run at all: fail everything instead of retrying forever. */
  private fail(message: string) {
    clearTimeout(this.watchdog);
    this.worker?.terminate();
    this.worker = null;
    this.ready = false;
    const pending = [...(this.active ? [this.active] : []), ...this.queue];
    this.active = null;
    this.queue = [];
    for (const request of pending) request.reject(new ScriptFailure(message, false));
    this.failure = message;
  }
}
