import {
  insertCompletionText,
  pickedCompletion,
  snippet,
  snippetCompletion,
  type Completion,
  type CompletionContext,
  type CompletionResult,
  type CompletionSource,
} from '@codemirror/autocomplete';
import type { EditorView } from '@codemirror/view';
import { latexCommands, latexEnvironments, sceneMacros, type LatexCommand, type LatexEnvironment } from './commands';

function commandCompletion(command: LatexCommand, boost = 0): Completion {
  const label = `\\${command.name}`;
  const base = { label, detail: command.detail, info: command.info, type: 'keyword', boost };
  if (!command.args?.length) return base;
  return snippetCompletion(`${label}${command.args.map((arg) => `{\${${arg}}}`).join('')}`, base);
}

function environmentSnippet(environment: LatexEnvironment): string {
  const { name, args = '', body = '\t${}' } = environment;
  return `${name}}${args}\n${body}\n\\end{${name}}`;
}

const commandOptions: readonly Completion[] = [
  ...sceneMacros.map((macro) => commandCompletion(macro, 2)),
  ...latexEnvironments.map((environment) =>
    snippetCompletion(`\\begin{${environmentSnippet(environment)}`, {
      label: `\\begin{${environment.name}}`,
      detail: environment.detail,
      type: 'type',
      boost: -1,
    }),
  ),
  ...latexCommands.map((command) => commandCompletion(command)),
];

type Apply = (view: EditorView, completion: Completion, from: number, to: number) => void;

// Bracket closing may already have put the `}` after the cursor.
function swallowBrace(apply: string | Apply): Apply {
  return (view, completion, from, to) => {
    const end = view.state.sliceDoc(to, to + 1) === '}' ? to + 1 : to;
    if (typeof apply !== 'string') return apply(view, completion, from, end);
    view.dispatch({
      ...insertCompletionText(view.state, apply, from, end),
      annotations: pickedCompletion.of(completion),
    });
  };
}

const environmentOptions: readonly Completion[] = latexEnvironments.map((environment) => {
  const apply = snippet(environmentSnippet(environment));
  return { label: environment.name, detail: environment.detail, type: 'type', apply: swallowBrace(apply) };
});

/** How many characters before the cursor `\end{` completion searches for an open environment. */
const environmentLookback = 20_000;

/** The innermost environment still open at the end of `text`, which `\end{` completes. */
function openEnvironment(text: string): string | null {
  const open: string[] = [];
  for (const [, kind, name] of text.matchAll(/\\(begin|end)\{([^}]*)\}/g)) {
    if (kind === 'begin') open.push(name);
    else if (open.at(-1) === name) open.pop();
  }
  return open.at(-1) ?? null;
}

/** Completes commands, environments and the scene macros in LaTeX. */
export const latexCompletions: CompletionSource = (context: CompletionContext): CompletionResult | null => {
  const environment = context.matchBefore(/\\(begin|end)\{[\w*]*$/);
  if (environment) {
    const from = environment.from + environment.text.indexOf('{') + 1;
    if (environment.text.startsWith('\\begin')) {
      return { from, options: environmentOptions, validFor: /^[\w*]*$/ };
    }
    const name = openEnvironment(context.state.sliceDoc(Math.max(0, from - environmentLookback), from));
    if (!name) return null;
    return {
      from,
      options: [{ label: name, type: 'type', detail: 'close', apply: swallowBrace(`${name}}`) }],
      validFor: /^[\w*]*$/,
    };
  }

  const command = context.matchBefore(/\\[a-zA-Z]*\*?$/);
  if (!command) return null;
  return { from: command.from, options: commandOptions, validFor: /^\\[a-zA-Z]*\*?$/ };
};
