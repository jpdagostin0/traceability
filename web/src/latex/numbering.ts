import type * as Ast from '@unified-latex/unified-latex-types';
import { printRaw } from '@unified-latex/unified-latex-util-print-raw';
import { argText, envName, isBlank, isMacro, lastArg } from './ast';

/** Environments that number their rows, starred forms excluded. */
export const numberedEnvironments = new Set(['equation', 'align', 'gather', 'alignat', 'flalign', 'multline']);

/** Environments that hold a single equation however many lines they span. */
const singleNumber = new Set(['equation', 'multline']);

/** Where a `\label` points: an element id and the number `\ref` prints. */
export interface Target {
  id: string;
  number: string;
}

/** The running equation number, shared by every environment of a document. */
export interface Counter {
  value: number;
}

export interface NumberedMath {
  /** TeX for KaTeX: a starred environment with explicit `\tag`s. */
  tex: string;
  /** Each `\label` key with the number of its row. */
  labels: Map<string, string>;
}

function splitRows(nodes: Ast.Node[]): { row: Ast.Node[]; separator: Ast.Macro | null }[] {
  const rows: { row: Ast.Node[]; separator: Ast.Macro | null }[] = [];
  let row: Ast.Node[] = [];
  for (const node of nodes) {
    if (isMacro(node, '\\')) {
      rows.push({ row, separator: node });
      row = [];
    } else {
      row.push(node);
    }
  }
  rows.push({ row, separator: null });
  return rows;
}

/** The text of `\tag{...}`, whether the parser attached the argument or left a group after it. */
function tagText(nodes: Ast.Node[], index: number): string {
  const tag = nodes[index] as Ast.Macro;
  if (tag.args?.length) return argText(tag);
  const next = nodes.slice(index + 1).find((n) => n.type !== 'whitespace');
  return next?.type === 'group' ? printRaw(next.content) : '';
}

/**
 * Rewrites an amsmath display environment for KaTeX, which has neither
 * `\label` nor document-wide numbering: every numbered row gets an explicit
 * `\tag`, and the labels found on the way are returned with their numbers.
 */
export function numberMath(env: Ast.Environment, counter: Counter): NumberedMath {
  const name = envName(env);
  const starred = name.endsWith('*');
  const base = starred ? name.slice(0, -1) : name;
  const labels = new Map<string, string>();
  const rows = singleNumber.has(base) ? [{ row: env.content, separator: null }] : splitRows(env.content);
  let body = '';
  for (const { row, separator } of rows) {
    const kept: Ast.Node[] = [];
    let numbered = !starred;
    let number: string | null = null;
    const keys: string[] = [];
    row.forEach((node, index) => {
      if (isMacro(node, 'nonumber', 'notag')) numbered = false;
      else if (isMacro(node, 'label')) keys.push(argText(node));
      else {
        if (isMacro(node, 'tag', 'tag*')) number = tagText(row, index);
        kept.push(node);
      }
    });
    let tex = printRaw(kept);
    if (number === null && numbered && !isBlank(kept)) {
      number = String(++counter.value);
      tex += `\\tag{${number}}`;
    }
    for (const key of keys) labels.set(key, number ?? '');
    body += tex + (separator ? printRaw(separator) : '');
  }
  const args = printRaw(env.args ?? []);
  const tex = base === 'equation' ? body : `\\begin{${base}*}${args}${body}\\end{${base}*}`;
  return { tex, labels };
}

/** Removes `\label`s from inline or `\[...\]` math, returning their keys. */
export function stripLabels(math: Ast.InlineMath | Ast.DisplayMath): string[] {
  const keys: string[] = [];
  math.content = math.content.filter((node) => {
    if (!isMacro(node, 'label')) return true;
    keys.push(printRaw(lastArg(node)).trim());
    return false;
  });
  return keys;
}
