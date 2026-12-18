import { indentUnit } from '@codemirror/language';
import { lintGutter } from '@codemirror/lint';
import { search } from '@codemirror/search';
import { EditorState, type Extension } from '@codemirror/state';
import { EditorView } from '@codemirror/view';
import CodeMirror, { type BasicSetupOptions } from '@uiw/react-codemirror';
import { useEffect, useMemo, useState } from 'react';
import { problemDiagnostics, report, reportedDiagnostics } from './diagnostics';
import { useEditorTheme } from './theme';
import type { EditorProps } from './types';

const setup: BasicSetupOptions = {
  foldGutter: false,
  // Each editor brings its own completion sources and keymap.
  autocompletion: false,
  completionKeymap: false,
};

const shared: Extension = [
  EditorState.tabSize.of(2),
  indentUnit.of('  '),
  search({ top: true }),
  lintGutter(),
  reportedDiagnostics,
];

interface CodeEditorProps extends EditorProps {
  /** Language, completion and anything else specific to one editor. */
  extensions: Extension;
  /** Accessible name of the editing area. */
  label: string;
  /** Called with each view the editor creates. */
  onView?: (view: EditorView) => void;
}

/** A CodeMirror editor that fills its parent and shows reported problems. */
export function CodeEditor({ value, onChange, problems, extensions, label, onView }: CodeEditorProps) {
  const theme = useEditorTheme();
  const [view, setView] = useState<EditorView | null>(null);
  const all = useMemo(
    // tabindex: contenteditable is tabbable already, but axe only counts
    // explicitly focusable content when checking the scroller around it.
    () => [shared, EditorView.contentAttributes.of({ 'aria-label': label, tabindex: '0' }), extensions],
    [label, extensions],
  );

  useEffect(() => {
    if (view) report(view, 'problems', problemDiagnostics(view.state.doc, problems ?? []));
  }, [view, problems]);

  return (
    <CodeMirror
      className="h-100 overflow-hidden"
      height="100%"
      value={value}
      onChange={(next) => onChange(next)}
      theme={theme}
      basicSetup={setup}
      extensions={all}
      onCreateEditor={(created) => {
        setView(created);
        onView?.(created);
      }}
    />
  );
}
