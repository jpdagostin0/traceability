import { isolateHistory } from '@codemirror/commands';
import type { EditorState } from '@codemirror/state';
import { EditorView } from '@codemirror/view';
import type { CameraPose } from '../engine/types';
import { editorText } from '../shell/editorText';
import { cameraKeyEdit } from './cameraKeys';

// Lets the rest of the UI edit the Lua script through its CodeMirror view, so
// changes are undoable and reach `onChange` like typing does.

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

/** Opens the callback the viewport writes annotations into. */
const annotateHeader = /^function\s+pipeline\.annotate\s*\(/;
/** The calls the viewport writes, which clearing removes. */
const annotationCall = /^\s*pl:(stroke|label|callout)\(/;

/**
 * Lines (1-based) of `function pipeline.annotate(...)` and of its closing
 * `end` at column 0 (null when unclosed); null when the function is missing.
 */
function annotateBlock(state: EditorState): { header: number; end: number | null } | null {
  const doc = state.doc;
  for (let line = 1; line <= doc.lines; line++) {
    if (!annotateHeader.test(doc.line(line).text)) continue;
    for (let end = line + 1; end <= doc.lines; end++) {
      if (/^end\b/.test(doc.line(end).text)) return { header: line, end };
    }
    return { header: line, end: null };
  }
  return null;
}

function editable(): EditorView | null {
  const view = current;
  return view?.dom.isConnected ? view : null;
}

/**
 * Appends `lines` to the end of `pipeline.annotate`, creating the function at
 * the end of the script when it is missing. One undo step per call. With
 * `select`, its last occurrence in the inserted text is selected and the
 * editor focused, so the user can type over it. False when there is no Lua
 * editor or the function has no `end` at column 0.
 */
export function insertAnnotation(lines: string[], select?: string): boolean {
  const view = editable();
  if (!view || lines.length === 0) return false;
  const doc = view.state.doc;
  const body = lines.map((line) => `  ${line}\n`).join('');
  const block = annotateBlock(view.state);
  let at: number;
  let insert: string;
  if (block?.end === null) return false;
  if (block) {
    at = doc.line(block.end).from;
    insert = body;
  } else {
    at = doc.length;
    const text = doc.toString();
    const gap = text.length === 0 ? '' : text.endsWith('\n\n') ? '' : text.endsWith('\n') ? '\n' : '\n\n';
    insert = `${gap}-- Strokes and labels drawn on the model in the viewport are added here.\nfunction pipeline.annotate(pl)\n${body}end\n`;
  }
  const found = select ? insert.lastIndexOf(select) : -1;
  const selection = found >= 0 ? { anchor: at + found, head: at + found + select!.length } : undefined;
  view.dispatch({
    changes: { from: at, insert },
    selection,
    effects: EditorView.scrollIntoView(selection?.anchor ?? at + insert.length - 1, { y: selection ? 'center' : 'nearest' }),
    annotations: isolateHistory.of('full'),
    userEvent: 'input.annotate',
  });
  if (selection) view.focus();
  return true;
}

/**
 * Removes the `pl:stroke` and `pl:label` lines of `pipeline.annotate` in one
 * undo step. False when there is no Lua editor or nothing to remove.
 */
export function removeAnnotations(): boolean {
  const view = editable();
  const block = view && annotateBlock(view.state);
  if (!view || !block?.end) return false;
  const doc = view.state.doc;
  const changes = [];
  for (let line = block.header + 1; line < block.end; line++) {
    const { from, to, text } = doc.line(line);
    if (annotationCall.test(text)) changes.push({ from, to: Math.min(to + 1, doc.length) });
  }
  if (changes.length === 0) return false;
  view.dispatch({ changes, annotations: isolateHistory.of('full'), userEvent: 'delete.annotate' });
  return true;
}

/**
 * Writes a `t.camera` keyframe at `time` into `pipeline.conf` (see
 * `cameraKeyEdit`), as one undo step in the Lua editor, or straight into the
 * stored script when the Lua tile is hidden. Throws with a message for the
 * user when the script cannot be edited safely.
 */
export function insertCameraKey(time: number, pose: CameraPose) {
  const view = editable();
  if (!view) {
    const source = editorText.lua.get();
    const edit = cameraKeyEdit(source, time, pose);
    editorText.lua.set(source.slice(0, edit.from) + edit.insert + source.slice(edit.to));
    return;
  }
  const edit = cameraKeyEdit(view.state.doc.toString(), time, pose);
  view.dispatch({
    changes: edit,
    effects: EditorView.scrollIntoView(edit.from, { y: 'center' }),
    annotations: isolateHistory.of('full'),
    userEvent: 'input.camera',
  });
}

/** Puts the cursor at the start of 1-based `line`, scrolls to it and focuses the editor. False without a Lua editor. */
export function goToLuaLine(line: number): boolean {
  const view = editable();
  if (!view) return false;
  const target = view.state.doc.line(Math.min(Math.max(1, line), view.state.doc.lines));
  view.dispatch({
    selection: { anchor: target.from, head: target.to },
    effects: EditorView.scrollIntoView(target.from, { y: 'center' }),
    userEvent: 'select',
  });
  view.focus();
  return true;
}
