// PGML, the markup of PG problem text, cut down to the supported subset:
// paragraphs, centering, *bold*, _italics_, [|verbatim|], math, substitutions
// and answer blanks.
import { PGError } from './perl';

/** Inline content of a paragraph. */
export type Inline =
  | { type: 'text'; text: string }
  | { type: 'code'; text: string }
  | { type: 'strong' | 'em'; children: Inline[] }
  | { type: 'math'; tex: string; display: boolean }
  | { type: 'blank'; index: number; width: number };

/** A paragraph of problem text. */
export interface Paragraph {
  center: boolean;
  children: Inline[];
}

/** What PGML needs from the Perl side: substitutions and answer blanks. */
export interface PgmlHost {
  /** `[$name]` in text. */
  text(name: string, line: number): string;
  /** `[$name]` in math: a MathObject's TeX. */
  tex(name: string, line: number): string;
  /** `[@ expr @]`, as text (or TeX in math). */
  evaluate(source: string, line: number, math: boolean): string;
  /** `[: formula :]`: the formula in the current context, as TeX. */
  formula(source: string, line: number): string;
  /** `[_]{expr}{width}`: registers the blank's answer and returns its index. */
  blank(source: string, width: number, line: number): number;
}

const blockChecks: [RegExp, string][] = [
  [/^ {4,}\S|^\t/, 'indented (preformatted) blocks are not supported'],
  [/^\s*([*+-]|\d+[.)])\s/, 'PGML lists are not supported'],
  [/^\s*#+\s/, 'PGML headings are not supported'],
  [/^\s*-{3,}\s*$/, 'horizontal rules are not supported'],
  [/^\s*:\s/, 'preformatted lines are not supported'],
  [/^\s*```/, 'code blocks are not supported'],
];

type Frame = { type: 'root' | 'strong' | 'em'; marker: string; children: Inline[] };

/** Parses a PGML block; `line` is the line number of its first line. */
export function parsePgml(source: string, line: number, host: PgmlHost): Paragraph[] {
  const lines = source.split('\n');
  const paragraphs: Paragraph[] = [];
  let current: { text: string[]; line: number } | null = null;
  const flush = () => {
    if (current) paragraphs.push(paragraph(current.text, current.line, host));
    current = null;
  };
  lines.forEach((text, i) => {
    if (!text.trim()) return flush();
    for (const [pattern, message] of blockChecks) if (pattern.test(text)) throw new PGError(message, line + i);
    current ??= { text: [], line: line + i };
    current.text.push(text.trim());
  });
  flush();
  return paragraphs;
}

function paragraph(lines: string[], line: number, host: PgmlHost): Paragraph {
  let text = lines.join('\n');
  let center = false;
  if (text.startsWith('>>')) {
    if (!text.endsWith('<<')) throw new PGError('right-aligned text (>> without <<) is not supported', line);
    center = true;
    text = text.slice(2, -2).trim();
  }
  return { center, children: inline(text, line, host) };
}

function closing(text: string, from: number, marker: string, what: string, line: number): number {
  const end = text.indexOf(marker, from);
  if (end < 0) throw new PGError(`${what} is not closed with ${marker}`, line);
  return end;
}

/** `[$name]` or `[$name[index]]` (an array element), with PGML's optional trailing stars. */
const substitution = /\[\$(\w+)(\[[^\]]*\])?\](\*{0,3})/g;

function substitute(name: string, index: string | undefined, line: number, host: PgmlHost, math: boolean): string {
  if (index) return host.evaluate(`$${name}${index}`, line, math);
  return math ? host.tex(name, line) : host.text(name, line);
}

/** Substitutions inside math: `[$name]`, `[$name[i]]` and `[@ expr @]`. */
function substituteMath(tex: string, line: number, host: PgmlHost): string {
  return tex
    .replace(/\[@([\s\S]*?)@\]\*{0,3}/g, (_, source: string) => host.evaluate(source, line, true))
    .replace(substitution, (_, name: string, index?: string) => substitute(name, index, line, host, true));
}

function substituteText(source: string, line: number, host: PgmlHost): string {
  return source.replace(substitution, (_, name: string, index?: string) => substitute(name, index, line, host, false));
}

/** The balanced `{...}` starting at `from`, or null when there is none. */
function braced(text: string, from: number, line: number): { content: string; end: number } | null {
  if (text[from] !== '{') return null;
  let depth = 0;
  for (let i = from; i < text.length; i++) {
    if (text[i] === '{') depth++;
    else if (text[i] === '}' && --depth === 0) return { content: text.slice(from + 1, i), end: i + 1 };
  }
  throw new PGError("an answer blank's {...} is not closed", line);
}

const opensAfter = (c: string | undefined) => c === undefined || /[\s([{"'\u2018\u201c-]/.test(c);

function inline(text: string, line: number, host: PgmlHost): Inline[] {
  const stack: Frame[] = [{ type: 'root', marker: '', children: [] }];
  const top = () => stack[stack.length - 1];
  const push = (node: Inline) => {
    const children = top().children;
    const last = children[children.length - 1];
    if (node.type === 'text' && last?.type === 'text') last.text += node.text;
    else children.push(node);
  };
  let at = line;
  let i = 0;
  while (i < text.length) {
    const rest = text.slice(i);
    const c = text[i];
    if (c === '\n') {
      at++;
      push({ type: 'text', text: ' ' });
      i++;
    } else if (c === '\\' && i + 1 < text.length) {
      push({ type: 'text', text: text[i + 1] });
      i += 2;
    } else if (rest.startsWith('[``')) {
      const end = closing(text, i + 3, '``]', 'display math [``', at);
      push({ type: 'math', tex: substituteMath(text.slice(i + 3, end), at, host), display: true });
      i = end + 3;
    } else if (rest.startsWith('[`')) {
      const end = closing(text, i + 2, '`]', 'math [`', at);
      push({ type: 'math', tex: substituteMath(text.slice(i + 2, end), at, host), display: false });
      i = end + 2;
    } else if (rest.startsWith('[::')) {
      const end = closing(text, i + 3, '::]', 'formula [::', at);
      push({ type: 'math', tex: host.formula(substituteText(text.slice(i + 3, end), at, host), at), display: true });
      i = end + 3;
    } else if (rest.startsWith('[:')) {
      const end = closing(text, i + 2, ':]', 'formula [:', at);
      push({ type: 'math', tex: host.formula(substituteText(text.slice(i + 2, end), at, host), at), display: false });
      i = end + 2;
    } else if (rest.startsWith('[|')) {
      const end = closing(text, i + 2, '|]', 'verbatim [|', at);
      push({ type: 'code', text: text.slice(i + 2, end) });
      i = end + 2;
      while (text[i] === '*') i++;
    } else if (/^\[[#!<]/.test(rest)) {
      const what = { '#': 'tables', '!': 'images', '<': 'links' }[rest[1]];
      throw new PGError(`PGML ${what} are not supported`, at);
    } else if (rest.startsWith('[%')) {
      i = closing(text, i + 2, '%]', 'comment [%', at) + 2;
    } else if (rest.startsWith('[@')) {
      const end = closing(text, i + 2, '@]', 'perl [@', at);
      push({ type: 'text', text: host.evaluate(text.slice(i + 2, end), at, false) });
      i = end + 2;
      while (text[i] === '*') i++;
    } else if (rest.startsWith('[$')) {
      const match = new RegExp(`^${substitution.source}`).exec(rest);
      if (!match) throw new PGError(`unsupported substitution ${rest.slice(0, 12)}… (only [$name] and [$name[i]] are supported)`, at);
      push({ type: 'text', text: substitute(match[1], match[2], at, host, false) });
      i += match[0].length;
    } else if (/^\[_+\]/.test(rest)) {
      const underscores = /^\[(_+)\]/.exec(rest)![1].length;
      let end = i + underscores + 2;
      const answer = braced(text, end, at);
      if (!answer) throw new PGError('an answer blank needs its answer: [_]{$answer}', at);
      end = answer.end;
      let width = Math.max(underscores, 5);
      const size = braced(text, end, at);
      if (size) {
        width = Number(size.content.trim());
        if (!Number.isInteger(width) || width < 1) throw new PGError('an answer blank width must be a positive whole number', at);
        end = size.end;
      }
      push({ type: 'blank', index: host.blank(answer.content, width, at), width });
      i = end;
    } else if ((c === '*' || c === '_') && top().marker === c && !/\s/.test(text[i - 1] ?? ' ')) {
      const frame = stack.pop()!;
      push({ type: frame.type as 'strong' | 'em', children: frame.children });
      i++;
    } else if ((c === '*' || c === '_') && opensAfter(text[i - 1]) && /\S/.test(text[i + 1] ?? ' ') && !stack.some((f) => f.marker === c)) {
      stack.push({ type: c === '*' ? 'strong' : 'em', marker: c, children: [] });
      i++;
    } else {
      push({ type: 'text', text: c });
      i++;
    }
  }
  // An unclosed * or _ was literal after all.
  while (stack.length > 1) {
    const frame = stack.pop()!;
    push({ type: 'text', text: frame.marker });
    for (const child of frame.children) push(child);
  }
  return stack[0].children;
}
