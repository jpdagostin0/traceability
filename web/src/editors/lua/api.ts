import { snippetCompletion, type Completion } from '@codemirror/autocomplete';
import api from '../../generated/api.json';
import type { ApiDocs, ApiItem, ApiParam, ApiSection } from '../../docs/types';
import { markdownInfo } from '../markdownInfo';

/** Completions for the pipeline API, indexed by where they apply. */
export interface ApiCompletions {
  /** Members after `<path>.`, keyed by path (`pipeline`, `pipeline.timeline`). */
  fields: Map<string, Completion[]>;
  /** The same members, completing a callback definition after `function <path>.`. */
  definitions: Map<string, Completion[]>;
  /** Methods after `<object>:`, keyed by the lowercased class name (`pass`, `track`). */
  methods: Map<string, Completion[]>;
  /** Global names the API defines (`pipeline`). */
  globals: Completion[];
  /** Whole callback definitions, `function pipeline.draw(pass) ... end`. */
  callbacks: Completion[];
}

function parameters(item: ApiItem): ApiParam[] {
  if (item.params.length) return item.params;
  const list = /\(([^)]*)\)/.exec(item.signature)?.[1] ?? '';
  return list
    .split(',')
    .map((name) => name.trim())
    .filter((name) => name && name !== '...')
    .map((name) => ({ name, type: 'any', optional: false, description: '' }));
}

// A function-typed argument is filled in with a function skeleton.
function argument(param: ApiParam): string {
  const fn = /^fun\(([^)]*)\)/.exec(param.type);
  if (!fn) return `\${${param.name}}`;
  const names = fn[1]
    .split(',')
    .map((part) => part.split(':')[0].replace('?', '').trim())
    .filter(Boolean);
  return `function(${names.join(', ')})\n\t\${}\nend`;
}

function documentation(item: ApiItem): string {
  const params = item.params.map(
    (param) => `- \`${param.name}\` \`${param.type}${param.optional ? '?' : ''}\` ${param.description}`,
  );
  const returns = item.returns.map((ret) => `- returns \`${ret.type}\` ${ret.description}`);
  return [`**${item.brief}**`, item.description, [...params, ...returns].join('\n')].filter(Boolean).join('\n\n');
}

function call(name: string, item: ApiItem, info: Completion['info']): Completion {
  const args = parameters(item).filter((param) => !param.optional);
  return snippetCompletion(`${name}(${args.map(argument).join(', ')})`, {
    label: name,
    detail: item.signature,
    info,
    type: item.kind === 'method' ? 'method' : 'function',
    boost: 1,
  });
}

function definition(name: string, item: ApiItem): string {
  const args = parameters(item).map((param) => param.name);
  return `${name}(${args.join(', ')})\n\t\${}\nend`;
}

function push<K, V>(map: Map<K, V[]>, key: K, value: V) {
  const list = map.get(key);
  if (list) list.push(value);
  else map.set(key, [value]);
}

function index(docs: ApiDocs): ApiCompletions {
  const result: ApiCompletions = {
    fields: new Map(),
    definitions: new Map(),
    methods: new Map(),
    globals: [],
    callbacks: [],
  };
  const sections = docs.references.find((reference) => reference.id === 'lua')?.sections ?? [];
  const byId = new Map<string, ApiSection>(sections.map((section) => [section.id, section]));
  const namespaces = new Set<string>();

  const namespace = (path: string) => {
    if (namespaces.has(path)) return;
    namespaces.add(path);
    const dot = path.lastIndexOf('.');
    const summary = byId.get(path)?.summary;
    const option: Completion = {
      label: path.slice(dot + 1),
      detail: path,
      type: 'namespace',
      info: summary ? markdownInfo(summary) : undefined,
    };
    if (dot < 0) result.globals.push(option);
    else {
      push(result.fields, path.slice(0, dot), option);
      namespace(path.slice(0, dot));
    }
  };

  for (const section of sections) {
    for (const item of section.items) {
      const colon = item.name.indexOf(':');
      if (colon >= 0) {
        const member = item.name.slice(colon + 1);
        push(result.methods, item.name.slice(0, colon).toLowerCase(), call(member, item, markdownInfo(documentation(item))));
        continue;
      }
      const dot = item.name.lastIndexOf('.');
      if (dot < 0) continue;
      const path = item.name.slice(0, dot);
      const member = item.name.slice(dot + 1);
      namespace(path);
      const info = markdownInfo(documentation(item));
      if (item.kind !== 'callback') {
        const plain = item.kind === 'field' || !/\(/.test(item.signature);
        push(result.fields, path, plain ? { label: member, detail: item.signature, type: 'property', info } : call(member, item, info));
        continue;
      }
      // Callbacks are defined by the script, not called.
      push(result.fields, path, { label: member, detail: item.signature, type: 'function', info });
      push(
        result.definitions,
        path,
        snippetCompletion(definition(member, item), { label: member, detail: 'callback', info, type: 'function', boost: 2 }),
      );
      result.callbacks.push(
        snippetCompletion(`function ${definition(item.name, item)}`, {
          label: `function ${item.name}(${parameters(item).map((param) => param.name).join(', ')})`,
          detail: 'callback',
          info,
          type: 'snippet',
        }),
      );
    }
  }
  return result;
}

/** Completions generated from the API reference. */
export const apiCompletions = index(api as ApiDocs);
