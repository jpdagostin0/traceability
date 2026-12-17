import { EditorView } from '@codemirror/view';

/**
 * Lets the rest of the UI edit the Lua script through its CodeMirror view,
 * so changes are undoable and reach `onChange` like typing does.
 */
let current: EditorView | null = null;

/** Called by the Lua editor with each view it creates. */
export function registerLuaView(view: EditorView) {
  current = view;
}

/** `shapes/gear.lua` -> `shapes.gear`, `shapes/init.lua` -> `shapes`; null for other files. */
export function moduleName(path: string): string | null {
  const match = /^(.*?)(?:\/init)?\.lua$/.exec(path);
  if (!match || !match[1] || match[1].includes('.')) return null;
  return match[1].replaceAll('/', '.');
}

/** A Lua identifier for a module: its last segment, cleaned up. */
function variableName(module: string): string {
  const name = module.slice(module.lastIndexOf('.') + 1).replace(/[^A-Za-z0-9_]/g, '_');
  return /^[0-9]/.test(name) ? `_${name}` : name || 'module';
}

/**
 * Inserts `local x = require 'a.b'` for the module file `path` after the
 * script's leading comments and requires. False when there is no Lua editor
 * or `path` is not a module.
 */
export function insertRequire(path: string): boolean {
  const view = current;
  const module = moduleName(path);
  if (!view?.dom.isConnected || !module) return false;
  const doc = view.state.doc;
  let line = 1;
  while (line <= doc.lines && /^\s*(--|$|local\s+\w+\s*=\s*require\b)/.test(doc.line(line).text)) line++;
  // Back up over blank lines so the require sits right after the header.
  while (line > 1 && !doc.line(line - 1).text.trim()) line--;
  const at = line <= doc.lines ? doc.line(line).from : doc.length;
  const statement = `local ${variableName(module)} = require '${module}'\n`;
  const insert = at === doc.length && doc.length > 0 && !doc.toString().endsWith('\n') ? `\n${statement}` : statement;
  view.dispatch({
    changes: { from: at, insert },
    selection: { anchor: at + insert.length - 1 },
    effects: EditorView.scrollIntoView(at, { y: 'center' }),
    userEvent: 'input.require',
  });
  return true;
}
