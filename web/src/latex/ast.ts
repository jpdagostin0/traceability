import type * as Ast from '@unified-latex/unified-latex-types';
import { printRaw } from '@unified-latex/unified-latex-util-print-raw';

/** Whether `node` is a macro, and one of `names` when any are given. */
export function isMacro(node: Ast.Node | undefined, ...names: string[]): node is Ast.Macro {
  return node?.type === 'macro' && (names.length === 0 || names.includes(node.content));
}

/** Content of the last argument, the mandatory one for most commands. */
export function lastArg(node: Ast.Macro | Ast.Environment): Ast.Node[] {
  const args = node.args ?? [];
  return args.length > 0 ? args[args.length - 1].content : [];
}

/** The argument written with `[...]`, if any. */
export function optionalArg(node: Ast.Macro): Ast.Node[] | null {
  const arg = node.args?.find((a) => a.openMark === '[' && a.content.length > 0);
  return arg ? arg.content : null;
}

/** `\section*` and friends carry the star as their first argument. */
export function isStarred(node: Ast.Macro): boolean {
  return node.args?.[0]?.openMark === '' && printRaw(node.args[0].content) === '*';
}

/** An environment's name; the parser may store it as nodes rather than a string. */
export function envName(env: Ast.Environment): string {
  return typeof env.env === 'string' ? env.env : printRaw(env.env);
}

/** The last argument as trimmed source text. */
export function argText(node: Ast.Macro): string {
  return printRaw(lastArg(node)).trim();
}

/** A string node. */
export function text(content: string): Ast.String {
  return { type: 'string', content };
}

/** Whether `nodes` hold nothing but whitespace, comments and paragraph breaks. */
export function isBlank(nodes: Ast.Node[]): boolean {
  return nodes.every((n) => n.type === 'whitespace' || n.type === 'comment' || n.type === 'parbreak');
}

/** Our slot in unified-latex's `_renderInfo`. */
const key = 'samplePipeline';

/** Attaches data computed ahead of time to a node so later passes can read it back. */
export function mark<T extends object>(node: Ast.Macro | Ast.Environment, data: T) {
  node._renderInfo = { ...node._renderInfo, [key]: data };
}

/** The data `mark` attached to `node`, if any. */
export function marked<T extends object>(node: Ast.Macro | Ast.Environment): T | undefined {
  const info = node._renderInfo as Record<string, unknown> | undefined;
  return info?.[key] as T | undefined;
}
