import { autocompletion } from '@codemirror/autocomplete';
import { EditorView } from '@codemirror/view';
import { CodeEditor } from './CodeEditor';
import { latexLanguage } from './languages';
import { latexCompletions } from './latex/completion';
import type { EditorProps } from './types';

const extensions = [latexLanguage, EditorView.lineWrapping, autocompletion({ override: [latexCompletions] })];

/** LaTeX source editor. */
export function LatexEditor(props: EditorProps) {
  return <CodeEditor {...props} extensions={extensions} label="LaTeX source" />;
}
