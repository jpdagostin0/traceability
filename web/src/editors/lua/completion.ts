import type { Completion, CompletionContext, CompletionResult, CompletionSource } from '@codemirror/autocomplete';
import { syntaxTree } from '@codemirror/language';
import { LSPPlugin } from '@codemirror/lsp-client';
import { apiCompletions } from './api';
import { luaGlobals, luaKeywords, luaLibraries } from './stdlib';

const keywordOptions: Completion[] = luaKeywords.map((label) => ({ label, type: 'keyword' }));

const globalOptions: Completion[] = [
  ...Object.entries(luaGlobals).map(([label, detail]) => ({
    label,
    detail,
    type: detail.includes('(') ? 'function' : 'variable',
  })),
  ...Object.keys(luaLibraries).map((label) => ({ label, detail: 'library', type: 'namespace' })),
];

const libraryOptions = new Map(
  Object.entries(luaLibraries).map(([library, members]) => [
    library,
    Object.entries(members).map(([label, detail]) => ({
      label,
      detail,
      type: detail.includes('(') ? 'function' : 'constant',
    })),
  ]),
);

const allMethods = [...apiCompletions.methods.values()].flat();

function insideStringOrComment(context: CompletionContext): boolean {
  const name = syntaxTree(context.state).resolveInner(context.pos, -1).name;
  return /string|comment/.test(name);
}

/** Whether a language server answers completion requests for this editor. */
function serverActive(context: CompletionContext): boolean {
  return !!context.view && !!LSPPlugin.get(context.view);
}

function members(context: CompletionContext, path: string, separator: string, from: number): Completion[] | null {
  if (separator === ':') {
    const object = path.slice(path.lastIndexOf('.') + 1).toLowerCase();
    const known = apiCompletions.methods.get(object);
    if (known) return known;
    // Without a server nothing knows the object's type; offer every method.
    return serverActive(context) ? null : allMethods;
  }
  const line = context.state.doc.lineAt(from);
  const before = context.state.sliceDoc(line.from, from - path.length - 1);
  if (/(^|\s)function\s+$/.test(before)) {
    const definitions = apiCompletions.definitions.get(path);
    if (definitions) return definitions;
  }
  const fields = apiCompletions.fields.get(path);
  if (fields) return fields;
  return serverActive(context) ? null : (libraryOptions.get(path) ?? null);
}

/**
 * Completes the pipeline API from the generated reference, plus Lua keywords
 * and the standard library. When a language server is attached it covers the
 * standard library and local names, so only the API completions remain here.
 */
export const luaCompletions: CompletionSource = (context: CompletionContext): CompletionResult | null => {
  if (insideStringOrComment(context)) return null;

  const access = context.matchBefore(/[A-Za-z_]\w*(?:\.[A-Za-z_]\w*)*[.:]\w*$/);
  if (access) {
    const [, path, separator, partial] = /^(.*)([.:])(\w*)$/.exec(access.text)!;
    const from = context.pos - partial.length;
    const options = members(context, path, separator, from);
    return options ? { from, options, validFor: /^\w*$/ } : null;
  }

  const word = context.matchBefore(/[A-Za-z_]\w*$/);
  if (!word && !context.explicit) return null;
  const from = word?.from ?? context.pos;
  const line = context.state.doc.lineAt(from);
  const statementStart = /^\s*$/.test(context.state.sliceDoc(line.from, from));

  const options = [
    ...apiCompletions.globals,
    ...(statementStart ? apiCompletions.callbacks : []),
    ...(serverActive(context) ? [] : [...keywordOptions, ...globalOptions]),
  ];
  return { from, options, validFor: /^\w*$/ };
};

/** Labels a server completion would duplicate, given what `luaCompletions` offers. */
export function staticLabels(result: CompletionResult | null): Set<string> {
  return new Set(result?.options.filter((option) => /^\w+$/.test(option.label)).map((option) => option.label));
}
