import defaultLatex from '../latex/default.tex?raw';
import defaultLua from '../../../lua/examples/default.lua?raw';

export { defaultLatex, defaultLua };

/** localStorage keys of everything the playground persists. */
export const storageKeys = {
  latex: 'sample-pipeline.latex',
  lua: 'sample-pipeline.lua',
  layout: 'sample-pipeline.layout',
  console: 'sample-pipeline.console-open',
} as const;
