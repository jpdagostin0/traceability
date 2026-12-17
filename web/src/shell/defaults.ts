import defaultLatex from '../latex/default.tex?raw';
import defaultLua from '../../../lua/examples/default.lua?raw';

export { defaultLatex, defaultLua };

/** localStorage keys of everything the playground persists. */
export const storageKeys = {
  latex: 'traceability.latex',
  lua: 'traceability.lua',
  layout: 'traceability.layout',
  console: 'traceability.console-open',
} as const;
