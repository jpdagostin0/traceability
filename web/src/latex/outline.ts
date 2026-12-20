import type * as Ast from '@unified-latex/unified-latex-types';
import { SKIP, visit } from '@unified-latex/unified-latex-util-visit';
import { printRaw } from '@unified-latex/unified-latex-util-print-raw';
import { sectionAnchor, timeAnchor, type AnchorSpec } from './anchors';
import { argText, envName, isMacro, isStarred, lastArg, mark, marked, optionalArg } from './ast';
import { numberedEnvironments, numberMath, stripLabels, type Counter, type Target } from './numbering';
import { theoremKind } from './theorems';
import { parseViewKeys, type ViewKeys } from './view';

/** What the document says about itself, gathered before it is converted to HTML. */
export interface Outline {
  labels: Map<string, Target>;
  title: Ast.Node[] | null;
  authors: Ast.Node[][];
  /** Null when `\date` is absent, which LaTeX prints as today. */
  date: Ast.Node[] | null;
  footnotes: Ast.Node[][];
}

/** On a sectioning command: its anchor and number (null when starred). */
export interface HeadingMark {
  id: string;
  number: string | null;
  /** An anchor written right after the heading, shown in it. */
  anchor?: AnchorMark;
}

/** On `\at`/`\atsection`: what it names (null when unreadable) and the macro as written. */
export interface AnchorMark {
  spec: AnchorSpec | null;
  raw: string;
}

/** On an `exercise` environment: its exercise number, shared with `\pgproblem`. */
export interface ExerciseMark {
  number: number;
}

/** On a theorem-like environment: its anchor and number (null when unnumbered). */
export interface TheoremMark {
  id: string;
  number: string | null;
}

/** On a numbered math environment: its anchor and the TeX rewritten with `\tag`s. */
export interface MathMark {
  id: string;
  tex: string;
}

/** On a `\footnote`: its number. */
export interface FootnoteMark {
  number: number;
}

/** On a captioned figure: its anchor. */
export interface FigureMark {
  id: string;
}

/** On a figure's or table's `\caption`: its label and number. */
export interface CaptionMark {
  kind: 'Figure' | 'Table';
  number: string;
}

/** On a `\pgproblem`: its exercise number in the document. */
export interface ProblemMark {
  number: number;
}

/** On a `\pview`: its parsed keys. */
export type ViewMark = ViewKeys;

/** Environments numbered as figures when they have a caption. */
export const figureEnvironments = new Set(['figure', 'figure*']);

/** Environments numbered as tables when they have a caption. */
export const tableEnvironments = new Set(['table', 'table*']);

/** Environment names that cannot clash with LaTeX ones, for blocks the outline inserts. */
export const titleBlockEnv = 'sp:maketitle';
export const footnotesEnv = 'sp:footnotes';

const headingLevels = ['section', 'subsection', 'subsubsection'];

function splitAuthors(nodes: Ast.Node[]): Ast.Node[][] {
  const authors: Ast.Node[][] = [[]];
  for (const node of nodes) {
    if (isMacro(node, 'and')) authors.push([]);
    else authors[authors.length - 1].push(node);
  }
  return authors.filter((author) => author.some((n) => n.type !== 'whitespace'));
}

/** The document body: the `document` environment if there is one, else everything. */
function body(root: Ast.Root): Ast.Node[] {
  const doc = root.content.find((n): n is Ast.Environment => n.type === 'environment' && envName(n) === 'document');
  return doc ? doc.content : root.content;
}

/**
 * Numbers sections, equations, figures and footnotes in document order, resolves
 * labels, and marks the nodes with what the HTML pass needs. The HTML pass
 * runs afterwards, so references may point forwards.
 */
export function outline(root: Ast.Root): Outline {
  const result: Outline = { labels: new Map(), title: null, authors: [], date: null, footnotes: [] };
  const counters = [0, 0, 0];
  const equations: Counter = { value: 0 };
  let headings = 0;
  let maths = 0;
  let figures = 0;
  let tables = 0;
  let problems = 0;
  let theorems = 0;
  let theoremIds = 0;
  let current: Target = { id: '', number: '' };
  const label = (key: string, target: Target) => {
    if (key && !result.labels.has(key)) result.labels.set(key, target);
  };

  visit(root, (node) => {
    if (Array.isArray(node) || node.type === 'argument') return;
    if (node.type === 'macro') {
      const level = headingLevels.indexOf(node.content);
      if (level >= 0) {
        const id = `tex-sec-${++headings}`;
        let number: string | null = null;
        if (!isStarred(node)) {
          counters[level]++;
          counters.fill(0, level + 1);
          if (level === 0) theorems = 0;
          number = counters.slice(0, level + 1).join('.');
          current = { id, number };
        }
        mark<HeadingMark>(node, { id, number });
        return;
      }
      switch (node.content) {
        case 'label':
          label(argText(node), current);
          return;
        case 'title':
          result.title = lastArg(node);
          return SKIP;
        case 'author':
          result.authors = splitAuthors(lastArg(node));
          return SKIP;
        case 'date':
          result.date = lastArg(node);
          return SKIP;
        case 'pview':
          mark<ViewMark>(node, parseViewKeys(optionalArg(node)));
          return SKIP;
        case 'pgproblem':
          mark<ProblemMark>(node, { number: ++problems });
          return SKIP;
        case 'at':
        case 'atsection':
          mark<AnchorMark>(node, anchorMark(node));
          return SKIP;
        case 'footnote':
          result.footnotes.push(structuredClone(lastArg(node)));
          mark<FootnoteMark>(node, { number: result.footnotes.length });
          return SKIP;
      }
      return;
    }
    if (node.type === 'environment' && envName(node) === 'exercise') {
      mark<ExerciseMark>(node, { number: ++problems });
      return;
    }
    const theorem = node.type === 'environment' ? theoremKind(node) : null;
    if (node.type === 'environment' && theorem) {
      const id = `tex-thm-${++theoremIds}`;
      // Like \newtheorem{theorem}{Theorem}[section] with every kind sharing the counter.
      const number = theorem.numbered ? (counters[0] > 0 ? `${counters[0]}.${++theorems}` : String(++theorems)) : null;
      mark<TheoremMark>(node, { id, number });
      // A label at the block's top level names the block.
      node.content = node.content.filter((n) => {
        if (!isMacro(n, 'label')) return true;
        label(argText(n), { id, number: number ?? '' });
        return false;
      });
      return;
    }
    const isTable = node.type === 'environment' && tableEnvironments.has(envName(node));
    if (node.type === 'environment' && (isTable || figureEnvironments.has(envName(node)))) {
      const caption = node.content.find((n): n is Ast.Macro => isMacro(n, 'caption'));
      if (!caption) return;
      const count = isTable ? ++tables : ++figures;
      const target = { id: `tex-${isTable ? 'tab' : 'fig'}-${count}`, number: String(count) };
      mark<FigureMark>(node, { id: target.id });
      mark<CaptionMark>(caption, { kind: isTable ? 'Table' : 'Figure', number: target.number });
      // A label inside a captioned figure names the figure, not the enclosing section.
      node.content = node.content.filter((n) => {
        if (!isMacro(n, 'label')) return true;
        label(argText(n), target);
        return false;
      });
      return;
    }
    if (node.type === 'mathenv' && numberedEnvironments.has(envName(node).replace(/\*$/, ''))) {
      const id = `tex-math-${++maths}`;
      const { tex, labels } = numberMath(node, equations);
      for (const [key, number] of labels) label(key, { id, number });
      mark<MathMark>(node, { id, tex });
      return SKIP;
    }
    if (node.type === 'verbatim') {
      // The line breaks right after \begin{verbatim} and before \end{verbatim} are not content.
      node.content = node.content.replace(/^\r?\n/, '').replace(/\r?\n$/, '');
      return;
    }
    if (node.type === 'inlinemath' || node.type === 'displaymath') {
      for (const key of stripLabels(node)) label(key, current);
      return SKIP;
    }
  });

  const content = body(root);
  const at = content.findIndex((n) => isMacro(n, 'maketitle'));
  if (at >= 0) content[at] = { type: 'environment', env: titleBlockEnv, content: [] };
  if (result.footnotes.length > 0) content.push({ type: 'environment', env: footnotesEnv, content: [] });
  gobbleSpaces(root);
  hoistAnchors(root);
  return result;
}

function anchorMark(node: Ast.Macro): AnchorMark {
  const arg = argText(node);
  const nth = node.content === 'atsection' ? optionalArg(node) : null;
  const occurrence = nth ? printRaw(nth) : null;
  const spec = node.content === 'at' ? timeAnchor(arg) : sectionAnchor(arg, occurrence);
  return { spec, raw: `\\${node.content}${occurrence !== null ? `[${occurrence}]` : ''}{${arg}}` };
}

/** Between a heading and its anchor: spaces, comments, labels and blank lines. */
const skippable = (node: Ast.Node) =>
  node.type === 'whitespace' || node.type === 'comment' || node.type === 'parbreak' || isMacro(node, 'label');

/** An anchor written right after `\section{...}` (and friends) moves into the heading. */
function hoistAnchors(root: Ast.Root) {
  visit(
    root,
    (nodes) => {
      for (let i = 0; i < nodes.length; i++) {
        const heading = nodes[i];
        if (!isMacro(heading) || !headingLevels.includes(heading.content)) continue;
        let j = i + 1;
        while (j < nodes.length && skippable(nodes[j])) j++;
        const anchor = nodes[j];
        if (!isMacro(anchor, 'at', 'atsection')) continue;
        const headingMark = marked<HeadingMark>(heading);
        const anchorData = marked<AnchorMark>(anchor);
        if (!headingMark || !anchorData) continue;
        mark<HeadingMark>(heading, { ...headingMark, anchor: anchorData });
        // The blank line after a hoisted anchor would leave an empty paragraph.
        let end = j + 1;
        while (end < nodes.length && (nodes[end].type === 'whitespace' || nodes[end].type === 'parbreak')) end++;
        nodes.splice(j, end - j);
      }
    },
    { includeArrays: true, test: Array.isArray },
  );
}

/** Commands without arguments that print text, after which TeX skips a space. */
const textCommands = new Set(['LaTeX', 'TeX', 'today', 'textbackslash', 'ldots', 'dots']);

/** TeX ends a control word at the first non-letter and drops the spaces after it. */
function gobbleSpaces(root: Ast.Root) {
  visit(
    root,
    (nodes) => {
      for (let i = nodes.length - 2; i >= 0; i--) {
        const node = nodes[i];
        if (isMacro(node) && textCommands.has(node.content) && !node.args?.length && nodes[i + 1].type === 'whitespace') {
          nodes.splice(i + 1, 1);
        }
      }
    },
    { includeArrays: true, test: Array.isArray },
  );
}
