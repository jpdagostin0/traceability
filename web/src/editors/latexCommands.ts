import { StateEffect, StateField, type Extension } from '@codemirror/state';
import { Decoration, EditorView } from '@codemirror/view';
import type { ViewSpec } from '../engine/types';
import { loadsPackage, packageEdit } from '../latex/packages';
import { figureSource, freshViewLabel } from '../latex/view';
import { editorText } from '../shell/editorText';

// Lets the rest of the UI edit the LaTeX document through its CodeMirror view,
// so changes are undoable and reach `onChange` like typing does.

let current: EditorView | null = null;
let hadFocus = false;

const flash = StateEffect.define<{ from: number; to: number } | null>();

const flashMark = Decoration.mark({ class: 'cm-inserted-flash' });
/** How long (ms) an inserted block stays highlighted. */
const flashTime = 1600;

const flashField = StateField.define({
  create: () => Decoration.none,
  update(marks, transaction) {
    marks = marks.map(transaction.changes);
    for (const effect of transaction.effects) {
      if (!effect.is(flash)) continue;
      marks = effect.value ? Decoration.set(flashMark.range(effect.value.from, effect.value.to)) : Decoration.none;
    }
    return marks;
  },
  provide: (field) => EditorView.decorations.from(field),
});

const flashTheme = EditorView.baseTheme({
  '.cm-inserted-flash': { backgroundColor: 'rgba(var(--mk-yellow-rgb), 0.3)' },
});

/** Registers the LaTeX editor's view and remembers whether the user has ever placed its cursor. */
export const latexCommandsExtension: Extension = [
  flashField,
  flashTheme,
  EditorView.focusChangeEffect.of((_state, focusing) => {
    if (focusing) hadFocus = true;
    return null;
  }),
];

/** Called by the LaTeX editor with each view it creates. */
export function registerLatexView(view: EditorView) {
  current = view;
  if (view.hasFocus) hadFocus = true;
}

/** Where inserted blocks go: the last cursor position, or before `\end{document}` if the editor never had focus. */
function insertionPoint(view: EditorView): number {
  const doc = view.state.doc;
  if (hadFocus) return view.state.selection.main.head;
  const end = doc.toString().lastIndexOf('\\end{document}');
  return end >= 0 ? end : doc.length;
}

/** Inserts `block` on lines of its own at the insertion point, then shows and briefly highlights it. */
function insertBlock(view: EditorView, block: string): boolean {
  if (!view.dom.isConnected) return false;
  const at = insertionPoint(view);
  const line = view.state.doc.lineAt(at);
  const before = line.text.slice(0, at - line.from);
  const after = line.text.slice(at - line.from);
  const doc = view.state.doc;
  const blankLine = (n: number) => n >= 1 && n <= doc.lines && !doc.line(n).text.trim();
  // A blank line on either side keeps the figure out of the surrounding paragraphs.
  const prefix = before.trim() ? '\n\n' : line.number > 1 && !blankLine(line.number - 1) ? '\n' : '';
  const suffix = after.trim() ? '\n\n' : line.number < doc.lines && !blankLine(line.number + 1) ? '\n' : '';
  const insert = prefix + block + suffix;
  const from = at + prefix.length;
  const to = from + block.length;
  view.dispatch({
    changes: { from: at, insert },
    selection: { anchor: to },
    effects: [flash.of({ from, to }), EditorView.scrollIntoView(from, { y: 'center' })],
    userEvent: 'input.embed',
  });
  window.setTimeout(() => {
    if (view.dom.isConnected) view.dispatch({ effects: flash.of(null) });
  }, flashTime);
  return true;
}

/** Inserts a `\pview` figure of `spec` into the LaTeX document. False when no LaTeX editor is open. */
export function embedView(spec: ViewSpec): boolean {
  const view = current;
  if (!view) return false;
  const label = freshViewLabel(view.state.doc.toString());
  return insertBlock(view, figureSource(spec, label));
}

/**
 * Adds `\usepackage{name}` to the preamble, through the LaTeX editor when it
 * is open, else to the stored text. False when the document loads it already.
 */
export function insertPackage(name: string): boolean {
  const view = current?.dom.isConnected ? current : null;
  const source = view ? view.state.doc.toString() : editorText.latex.get();
  if (loadsPackage(source, name)) return false;
  const edit = packageEdit(source, name);
  if (!view) {
    editorText.latex.set(source.slice(0, edit.from) + edit.insert + source.slice(edit.from));
    return true;
  }
  view.dispatch({
    changes: edit,
    effects: [flash.of({ from: edit.from, to: edit.from + edit.insert.length }), EditorView.scrollIntoView(edit.from, { y: 'center' })],
    userEvent: 'input.package',
  });
  window.setTimeout(() => {
    if (view.dom.isConnected) view.dispatch({ effects: flash.of(null) });
  }, flashTime);
  return true;
}

/** Inserts an `\includegraphics` of the project image `path`. False when no LaTeX editor is open. */
export function insertGraphic(path: string): boolean {
  const view = current;
  if (!view) return false;
  return insertBlock(view, `\\includegraphics[width=0.6\\textwidth]{${path}}`);
}
