// `tabular` as an HTML table: column alignment and vertical rules from the
// column spec, horizontal rules from \hline and the booktabs rules, and
// \multicolumn spans.
import { parseTabularSpec } from '@unified-latex/unified-latex-ctan/package/tabularx';
import type * as Ast from '@unified-latex/unified-latex-types';
import { parseAlignEnvironment } from '@unified-latex/unified-latex-util-align';
import { htmlLike } from '@unified-latex/unified-latex-util-html-like';
import { printRaw } from '@unified-latex/unified-latex-util-print-raw';
import { isMacro } from './ast';

/** Horizontal rules and the class they give the row below them. */
const rules: Record<string, string> = {
  hline: 'tex-rule',
  toprule: 'tex-rule-heavy',
  midrule: 'tex-rule',
  bottomrule: 'tex-rule-heavy',
};

type Column = { align: 'left' | 'center' | 'right'; before: boolean; after: boolean };

function columns(spec: Ast.Node[]): Column[] {
  try {
    return parseTabularSpec(spec).map((c) => ({
      align: c.alignment.alignment === 'center' || c.alignment.alignment === 'right' ? c.alignment.alignment : 'left',
      before: c.pre_dividers.some((d) => d.type === 'vert_divider'),
      after: c.post_dividers.some((d) => d.type === 'vert_divider'),
    }));
  } catch {
    return [];
  }
}

const blank = (n: Ast.Node) => n.type === 'whitespace' || n.type === 'parbreak' || n.type === 'comment';

/** Strips leading rules off a cell; returns the classes they give the row. */
function takeRules(cell: Ast.Node[]): { classes: string[]; rest: Ast.Node[] } {
  const classes: string[] = [];
  let i = 0;
  for (; i < cell.length; i++) {
    const node = cell[i];
    if (blank(node)) continue;
    if (node.type === 'macro' && node.content in rules) {
      classes.push(rules[node.content]);
      continue;
    }
    if (isMacro(node, 'cline')) continue;
    break;
  }
  return { classes, rest: cell.slice(i) };
}

function trim(nodes: Ast.Node[]): Ast.Node[] {
  let start = 0;
  let end = nodes.length;
  while (start < end && blank(nodes[start])) start++;
  while (end > start && blank(nodes[end - 1])) end--;
  return nodes.slice(start, end);
}

function argContent(node: Ast.Macro, index: number): Ast.Node[] {
  return node.args?.[index]?.content ?? [];
}

function style(column: Column | undefined, first: boolean, align?: Column['align']): string {
  const parts: string[] = [];
  const a = align ?? column?.align;
  if (a && a !== 'left') parts.push(`text-align: ${a}`);
  if (column?.before && first) parts.push('border-left: 1px solid');
  if (column?.after) parts.push('border-right: 1px solid');
  return parts.join('; ');
}

/** The `tabular` environment replacement. */
export function tabular(env: Ast.Environment): Ast.Macro {
  // `tabular` takes an optional position then the column spec.
  const args = env.args ?? [];
  const spec = columns(args[args.length - 1]?.content ?? []);
  const rows: { classes: string[]; cells: Ast.Macro[] }[] = [];
  let pending: string[] = [];
  for (const row of parseAlignEnvironment(env.content)) {
    const [first, ...others] = row.cells;
    const { classes, rest } = takeRules(first ?? []);
    pending.push(...classes);
    const cells = [rest, ...others].map(trim);
    // A row of rules only: they apply to the next row, or close the table.
    if (cells.length === 1 && cells[0].length === 0) continue;
    rows.push({ classes: pending, cells: cellsOf(cells, spec) });
    pending = [];
  }
  const last = rows[rows.length - 1];
  if (last && pending.length > 0) last.classes.push(pending.includes('tex-rule-heavy') ? 'tex-rule-heavy-below' : 'tex-rule-below');
  const trs = rows.map(({ classes, cells }) =>
    htmlLike({ tag: 'tr', attributes: classes.length > 0 ? { className: [...new Set(classes)].join(' ') } : {}, content: cells }),
  );
  return htmlLike({ tag: 'table', attributes: { className: 'tex-tabular' }, content: [htmlLike({ tag: 'tbody', content: trs })] });
}

function cellsOf(cells: Ast.Node[][], spec: Column[]): Ast.Macro[] {
  let col = 0;
  return cells.map((cell, i) => {
    const only = cell.length === 1 ? cell[0] : null;
    const attributes: Record<string, string> = {};
    let content = cell;
    let span = 1;
    let align: Column['align'] | undefined;
    if (only && isMacro(only, 'multicolumn')) {
      span = Math.max(1, Number(printRaw(argContent(only, 0))) || 1);
      align = columns(argContent(only, 1))[0]?.align;
      content = argContent(only, 2);
      if (span > 1) attributes.colspan = String(span);
    }
    const css = style(spec[col + span - 1], i === 0, align);
    if (css) attributes.style = css;
    col += span;
    return htmlLike({ tag: 'td', attributes, content });
  });
}
