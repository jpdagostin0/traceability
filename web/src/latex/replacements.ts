import type * as Ast from '@unified-latex/unified-latex-types';
import { wrapPars } from '@unified-latex/unified-latex-to-hast';
import { htmlLike } from '@unified-latex/unified-latex-util-html-like';
import { printRaw } from '@unified-latex/unified-latex-util-print-raw';
import { argText, envName, isMacro, lastArg, marked, optionalArg, text } from './ast';
import { anchorOccurrenceAttr, anchorSectionAttr, anchorTimeAttr } from './anchors';
import type { AnchorMark, CaptionMark, ExerciseMark, FigureMark, FootnoteMark, HeadingMark, MathMark, Outline, ProblemMark, TheoremMark, ViewMark } from './outline';
import { numberedEnvironments } from './numbering';
import { figureEnvironments, footnotesEnv, tableEnvironments, titleBlockEnv } from './outline';
import { tabular } from './tabular';
import { theoremEnvironments, theoremKind, theoremNote } from './theorems';
import { parseViewKeys } from './view';

type Attributes = Record<string, string>;

const el = (tag: string, attributes: Attributes, content: Ast.Node | Ast.Node[] = []) =>
  htmlLike({ tag, attributes, content });

const nothing = () => text('');

const today = () =>
  new Date().toLocaleDateString('en-US', { year: 'numeric', month: 'long', day: 'numeric' });

function heading(tag: string) {
  return (node: Ast.Macro) => {
    const mark = marked<HeadingMark>(node);
    const number = mark?.number ? [el('span', { className: 'tex-secnum' }, text(mark.number))] : [];
    const attributes: Attributes = { className: 'tex-heading' };
    if (mark) attributes.id = mark.id;
    const chip = mark?.anchor ? [anchorChip(mark.anchor)] : [];
    return el(tag, attributes, [...number, ...lastArg(node), ...chip]);
  };
}

/** A placeholder the React pass turns into a time chip that seeks the scene (`\at`, `\atsection`). */
function anchorChip(anchor: AnchorMark) {
  const attributes: Attributes = { className: 'tex-at', 'data-at-raw': anchor.raw };
  if (anchor.spec?.time !== undefined) attributes[anchorTimeAttr] = String(anchor.spec.time);
  if (anchor.spec?.section !== undefined) attributes[anchorSectionAttr] = anchor.spec.section;
  if (anchor.spec?.occurrence !== undefined) attributes[anchorOccurrenceAttr] = String(anchor.spec.occurrence);
  return el('span', attributes);
}

function anchor(node: Ast.Macro) {
  return anchorChip(marked<AnchorMark>(node) ?? { spec: null, raw: `\\${node.content}` });
}

const isHtmlTag = (node: Ast.Node, tag: string) => isMacro(node, `html-tag:${tag}`);

/** `hint` and `solution` inside an `exercise`: collapsed until opened. */
function reveal(label: string) {
  return (env: Ast.Environment) =>
    el('details', { className: `tex-exercise-${label.toLowerCase()}` }, [el('summary', {}, text(label)), ...wrapPars(env.content)]);
}

/** `\begin{exercise} ... \end{exercise}`: a numbered question box; its hints and solutions go last. */
function exercise(env: Ast.Environment) {
  const number = marked<ExerciseMark>(env)?.number ?? 0;
  const isReveal = (n: Ast.Node) =>
    (n.type === 'environment' && ['hint', 'solution'].includes(envName(n))) || isHtmlTag(n, 'details');
  const body = env.content.filter((n) => !isReveal(n));
  const reveals = env.content.filter(isReveal);
  return el('div', { className: 'tex-exercise', 'data-exercise': String(number) }, [
    el('div', { className: 'tex-exercise-body' }, wrapPars(body)),
    ...reveals,
  ]);
}

/**
 * `\begin{theorem}[note] ... \end{theorem}` and its kin: a box whose first
 * paragraph opens with "Theorem 2.1 (note)."; a proof ends with a QED mark.
 */
function theorem(env: Ast.Environment) {
  const kind = theoremKind(env);
  if (!kind) return el('div', {}, wrapPars(env.content));
  const mark = marked<TheoremMark>(env);
  const note = theoremNote(env);
  // amsthm: a proof's note replaces the word (`\begin{proof}[Proof of Theorem 2.1]`).
  const replaced = kind.kind === 'proof' && note !== null;
  const head = replaced ? note : [text(kind.word), ...(mark?.number ? [text(` ${mark.number}`)] : [])];
  const noteNodes = note && !replaced ? [text(' '), el('span', { className: 'tex-thm-title' }, [text('('), ...note, text(')')])] : [];
  const lead = [el('span', { className: 'tex-thm-head' }, [...head, ...noteNodes, text('.')]), text(' ')];
  // Leading blank lines would put the head in a paragraph of its own.
  let start = 0;
  while (start < env.content.length && ['whitespace', 'parbreak', 'comment'].includes(env.content[start].type)) start++;
  const content = [...lead, ...env.content.slice(start)];
  if (kind.kind === 'proof') content.push(el('span', { className: 'tex-qed', 'aria-label': 'End of proof' }, text('∎')));
  const attributes: Attributes = { className: `tex-thm tex-thm-${kind.kind}` };
  if (mark) attributes.id = mark.id;
  return el('div', attributes, wrapPars(content));
}

function reference(outline: Outline, parenthesised: boolean) {
  return (node: Ast.Macro) => {
    const key = argText(node);
    const target = outline.labels.get(key);
    if (!target?.number) {
      return el('span', { className: 'tex-ref tex-ref-missing', title: `Undefined reference: ${key}` }, text('??'));
    }
    const label = parenthesised ? `(${target.number})` : target.number;
    return el('a', { className: 'tex-ref', href: `#${target.id}` }, withMath(label));
  };
}

/** A manual `\tag` may hold `$...$`; keep that part as math. */
function withMath(label: string): Ast.Node[] {
  return label
    .split('$')
    .map((part, i): Ast.Node => (i % 2 === 1 ? { type: 'inlinemath', content: [text(part)] } : text(part)));
}

/** Scene macros typeset as math wherever they are written. */
function sceneValue(node: Ast.Macro): Ast.InlineMath {
  return { type: 'inlinemath', content: [node] };
}

function titleBlock(outline: Outline) {
  return () => {
    const parts: Ast.Node[] = [];
    if (outline.title) parts.push(el('h1', { className: 'tex-title' }, structuredClone(outline.title)));
    if (outline.authors.length > 0) {
      const authors = outline.authors.map((a) => el('span', { className: 'tex-author' }, structuredClone(a)));
      parts.push(el('div', { className: 'tex-authors' }, authors));
    }
    const date = outline.date ? structuredClone(outline.date) : [text(today())];
    if (date.length > 0) parts.push(el('div', { className: 'tex-date' }, date));
    return el('header', { className: 'tex-titleblock' }, parts);
  };
}

function footnotes(outline: Outline) {
  return () =>
    el('section', { className: 'tex-footnotes' }, [
      el(
        'ol',
        {},
        outline.footnotes.map((note, i) =>
          el('li', { id: `tex-fn-${i + 1}` }, [
            ...note,
            text(' '),
            el('a', { className: 'tex-fnback', href: `#tex-fnref-${i + 1}`, title: 'Back to the text' }, text('↩')),
          ]),
        ),
      ),
    ]);
}

function description(env: Ast.Environment) {
  const items = env.content.filter((n): n is Ast.Macro => isMacro(n, 'item'));
  const content = items.flatMap((item) => [
    el('dt', {}, optionalArg(item) ?? []),
    el('dd', {}, wrapPars(lastArg(item))),
  ]);
  return el('dl', { className: 'tex-description' }, content);
}

function figure(env: Ast.Environment) {
  const mark = marked<FigureMark>(env);
  const attributes: Attributes = { className: tableEnvironments.has(envName(env)) ? 'tex-figure tex-table' : 'tex-figure' };
  if (mark) attributes.id = mark.id;
  return el('figure', attributes, env.content);
}

function caption(node: Ast.Macro) {
  const mark = marked<CaptionMark>(node);
  const prefix = mark ? [el('span', { className: 'tex-caption-label' }, text(`${mark.kind} ${mark.number}.`)), text(' ')] : [];
  return el('figcaption', { className: 'tex-caption' }, [...prefix, ...lastArg(node)]);
}

/** A placeholder the React pass turns into an image from the project files. */
function graphic(node: Ast.Macro) {
  const options = optionalArg(node);
  return el('span', {
    className: 'tex-graphic-slot',
    'data-graphic': argText(node),
    'data-options': options ? printRaw(options) : '',
  });
}

/** A placeholder the React pass turns into a live still of the scene. */
function view(node: Ast.Macro) {
  const keys = marked<ViewMark>(node) ?? parseViewKeys(optionalArg(node));
  return el('div', { className: 'tex-pview', 'data-pview': JSON.stringify(keys) });
}

/** A placeholder the React pass turns into a WeBWorK problem from `problems/<name>.pg`. */
function problem(node: Ast.Macro) {
  const number = marked<ProblemMark>(node)?.number ?? 0;
  return el('div', { className: 'tex-pgproblem', 'data-pgproblem': argText(node), 'data-number': String(number) });
}

function block(tag: string, className: string) {
  return (env: Ast.Environment) => el(tag, { className }, wrapPars(env.content));
}

/** Custom HTML for the commands and environments this typesetter supports beyond unified-latex's defaults. */
export function replacements(outline: Outline) {
  const macroReplacements: Record<string, (node: Ast.Macro) => Ast.Node> = {
    documentclass: nothing,
    usepackage: nothing,
    title: nothing,
    author: nothing,
    date: nothing,
    label: nothing,
    newpage: nothing,
    clearpage: nothing,
    tableofcontents: nothing,
    centering: nothing,
    newtheorem: nothing,
    theoremstyle: nothing,
    qedhere: nothing,
    caption,
    pview: view,
    pgproblem: problem,
    at: anchor,
    atsection: anchor,
    includegraphics: graphic,
    maketitle: titleBlock(outline),
    section: heading('h2'),
    subsection: heading('h3'),
    subsubsection: heading('h4'),
    ref: reference(outline, false),
    eqref: reference(outline, true),
    footnote: (node) => {
      const number = marked<FootnoteMark>(node)?.number ?? 0;
      return el('sup', { className: 'tex-fnref', id: `tex-fnref-${number}` }, [
        el('a', { href: `#tex-fn-${number}` }, text(String(number))),
      ]);
    },
    textsc: (node) => el('span', { className: 'textsc' }, lastArg(node)),
    textup: (node) => el('span', { className: 'textup' }, lastArg(node)),
    textnormal: (node) => el('span', { className: 'textnormal' }, lastArg(node)),
    today: () => text(today()),
    ldots: () => text('…'),
    dots: () => text('…'),
    textbackslash: () => text('\\'),
    LaTeX: () => el('span', { className: 'tex-logo', 'aria-label': 'LaTeX' }, [
      text('L'),
      el('span', { className: 'tex-logo-a' }, text('a')),
      text('T'),
      el('span', { className: 'tex-logo-e' }, text('e')),
      text('X'),
    ]),
    TeX: () => el('span', { className: 'tex-logo', 'aria-label': 'TeX' }, [
      text('T'),
      el('span', { className: 'tex-logo-e' }, text('e')),
      text('X'),
    ]),
    ptime: sceneValue,
    pvolume: sceneValue,
    parea: sceneValue,
    ptrack: sceneValue,
  };

  const environmentReplacements: Record<string, (env: Ast.Environment) => Ast.Macro | Ast.String | Ast.Environment> = {
    [titleBlockEnv]: titleBlock(outline),
    [footnotesEnv]: footnotes(outline),
    abstract: (env) =>
      el('div', { className: 'tex-abstract' }, [
        el('div', { className: 'tex-abstract-title' }, text('Abstract')),
        ...wrapPars(env.content),
      ]),
    exercise,
    hint: reveal('Hint'),
    solution: reveal('Solution'),
    quote: block('blockquote', 'tex-quote'),
    quotation: block('blockquote', 'tex-quote'),
    description,
  };

  for (const name of [...figureEnvironments, ...tableEnvironments]) environmentReplacements[name] = figure;
  environmentReplacements.tabular = tabular;
  for (const name of theoremEnvironments) environmentReplacements[name] = theorem;

  for (const env of numberedEnvironments) {
    for (const name of [env, `${env}*`]) {
      environmentReplacements[name] = (node) => {
        const mark = marked<MathMark>(node);
        const tex = mark?.tex ?? printRaw(node);
        const attributes: Attributes = { className: 'tex-display', 'data-tex': tex, 'data-source': printRaw(node) };
        if (mark) attributes.id = mark.id;
        return el('div', attributes);
      };
    }
  }

  return { macroReplacements, environmentReplacements };
}
