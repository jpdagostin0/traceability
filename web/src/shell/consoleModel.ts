import { useSyncExternalStore } from 'react';
import { useEngine } from '../engine/react';
import type { Engine, ScriptProblem } from '../engine/types';

/** The level of a printed line. */
export type LogLevel = 'error' | 'warn' | 'info';

/** Which levels the Console shows: everything, warnings and errors, or errors only. */
export type LevelFilter = 'all' | 'warn' | 'error';

/** A printed line and its level. */
export interface ConsoleLine {
  text: string;
  level: LogLevel;
}

/** What the Console shows. */
export interface ConsoleSnapshot {
  lines: ConsoleLine[];
  problem: ScriptProblem | null;
  filter: LevelFilter;
  /** Lines `print` produced, cleared ones included. */
  total: number;
}

/** `print('warning: ...')` and `print('error: ...')` are the script's way to raise a level. */
function logLevel(line: string): LogLevel {
  if (/^\s*(error|err|fatal)\b[:\s]/i.test(line)) return 'error';
  if (/^\s*(warning|warn)\b[:\s]/i.test(line)) return 'warn';
  return 'info';
}

const shown: Record<LevelFilter, readonly LogLevel[]> = {
  all: ['error', 'warn', 'info'],
  warn: ['error', 'warn'],
  error: ['error'],
};

/** Whether `next` is `prev` with lines added at the end, as the engine does between frames. */
const appends = (prev: readonly string[], next: readonly string[]) =>
  next.length >= prev.length && prev.every((line, i) => next[i] === line);

/**
 * The Console's view of the engine's output. Clearing hides the lines seen so
 * far; the engine's logs restart with each script run, which ends the clear.
 */
function createConsoleModel(engine: Engine) {
  const listeners = new Set<() => void>();
  let logs = engine.getState().logs;
  let problem = engine.getState().problem;
  let skip = 0;
  let filter: LevelFilter = 'all';
  let snapshot: ConsoleSnapshot;

  const build = () => {
    const lines = logs
      .slice(skip)
      .map((text) => ({ text, level: logLevel(text) }))
      .filter((line) => shown[filter].includes(line.level));
    snapshot = { lines, problem, filter, total: logs.length };
    for (const listener of listeners) listener();
  };
  build();

  engine.subscribe(() => {
    const state = engine.getState();
    if (state.logs === logs && state.problem === problem) return;
    if (state.logs !== logs && !appends(logs, state.logs)) skip = 0;
    logs = state.logs;
    problem = state.problem;
    build();
  });

  return {
    get: () => snapshot,
    subscribe(listener: () => void) {
      listeners.add(listener);
      return () => {
        listeners.delete(listener);
      };
    },
    clear() {
      skip = logs.length;
      build();
    },
    setFilter(next: LevelFilter) {
      filter = next;
      build();
    },
  };
}

/** The Console's state with its `clear` and `setFilter` actions. */
export type ConsoleModel = ReturnType<typeof createConsoleModel>;

const models = new WeakMap<Engine, ConsoleModel>();

/** The Console model of `engine`, shared by the tile bar and the tile body. */
export function consoleModel(engine: Engine): ConsoleModel {
  let model = models.get(engine);
  if (!model) {
    model = createConsoleModel(engine);
    models.set(engine, model);
  }
  return model;
}

/** The Console's current snapshot and its model. */
export function useConsole(): [ConsoleSnapshot, ConsoleModel] {
  const model = consoleModel(useEngine());
  return [useSyncExternalStore(model.subscribe, model.get), model];
}
