import { autocompletion } from '@codemirror/autocomplete';
import { EditorView } from '@codemirror/view';
import { CodeEditor } from './CodeEditor';
import { latexLanguage } from './languages';
import { latexCompletions } from './latex/completion';
import { latexCommandsExtension, registerLatexView } from './latexCommands';
import type { EditorProps } from './types';

const extensions = [
  latexLanguage,
  EditorView.lineWrapping,
  autocompletion({ override: [latexCompletions] }),
  latexCommandsExtension,
];

/** LaTeX source editor; other panels insert into it through `latexCommands`. */
export function LatexEditor(props: EditorProps) {
  return <CodeEditor {...props} extensions={extensions} label="LaTeX source" onView={registerLatexView} />;
}
