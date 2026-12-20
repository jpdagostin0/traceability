// What the typesetter supports, for the LaTeX > Packages dialog, and the
// preamble edits that load a package.

/** A package or group of commands the Compiled tile understands. */
export interface PackageSupport {
  name: string;
  /** The package `\usepackage` would load in real LaTeX; null for built-in or Traceability commands. */
  package: string | null;
  summary: string;
  commands: string[];
}

/**
 * The honest list: what latex/document.ts, replacements.ts, numbering.ts and
 * graphics.ts handle, with math typeset by KaTeX.
 */
export const supported: PackageSupport[] = [
  {
    name: 'amsmath',
    package: 'amsmath',
    summary: 'Numbered displays with labels and references; KaTeX supplies the math commands.',
    commands: ['equation', 'align', 'gather', 'alignat', 'flalign', 'multline', 'starred forms', '\\tag', '\\eqref', '\\text', 'pmatrix and friends'],
  },
  {
    name: 'amssymb',
    package: 'amssymb',
    summary: 'The AMS symbols (\\mathbb, \\leqslant, ...), all built into KaTeX.',
    commands: ['\\mathbb', '\\mathfrak', '\\varnothing', '\\leqslant'],
  },
  {
    name: 'amsthm',
    package: 'amsthm',
    summary: 'Built-in theorem blocks numbered per section (one shared counter); \\newtheorem is accepted and ignored.',
    commands: [
      'definition, theorem, proposition, lemma, corollary, example (numbered; starred forms not)',
      'remark, note, proof (with an end-of-proof mark)',
      '\\begin{theorem}[name] for a note in the head',
      '\\label inside a block for \\ref',
    ],
  },
  {
    name: 'graphicx',
    package: 'graphicx',
    summary: 'Images from the project files.',
    commands: ['\\includegraphics[width=..., height=..., scale=...]{path}'],
  },
  {
    name: 'booktabs',
    package: 'booktabs',
    summary: 'Table rules for tabular.',
    commands: ['\\toprule', '\\midrule', '\\bottomrule'],
  },
  {
    name: 'Traceability',
    package: null,
    summary: 'Live values and views of the running scene; no package needed (or available in real LaTeX).',
    commands: [
      '\\pview[time=, yaw=, pitch=, radius=, focus={x, y, z}, width=]',
      '\\ptime',
      '\\pvolume',
      '\\parea',
      '\\ptrack{name}',
      '\\at{seconds}, \\atsection{timeline section}: the scene time a passage belongs to',
    ],
  },
  {
    name: 'WeBWorK',
    package: null,
    summary: 'Interactive exercises: problems/<name>.pg in the project files, written in a subset of WeBWorK PG/PGML.',
    commands: ['\\pgproblem{name}', 'exercise environment with hint and solution'],
  },
  {
    name: 'Document',
    package: null,
    summary: 'Built-in structure of the article class.',
    commands: [
      '\\title \\author \\date \\maketitle \\today',
      '\\section \\subsection \\subsubsection (and starred), \\paragraph \\subparagraph',
      '\\label \\ref',
      'abstract, quote, quotation, description, itemize, enumerate',
      'figure with \\caption and \\centering',
      'table with \\caption; tabular with column rules, \\hline and \\multicolumn',
      '\\footnote \\emph \\textbf \\textit \\textsc \\texttt',
      '\\LaTeX \\TeX \\ldots',
    ],
  },
];

/** Whether `source` loads the package `name`, alone or in a list. */
export function loadsPackage(source: string, name: string): boolean {
  return [...source.matchAll(/\\usepackage\s*(?:\[[^\]]*\])?\s*\{([^}]*)\}/g)].some((m) =>
    m[1].split(',').some((p) => p.trim() === name),
  );
}

/** The edit adding `\usepackage{name}` after the preamble's last `\usepackage`, else after `\documentclass`, else at the top. */
export function packageEdit(source: string, name: string): { from: number; insert: string } {
  const begin = source.indexOf('\\begin{document}');
  const preamble = [...source.matchAll(/^[^%\n]*\\(usepackage|documentclass)\b.*$/gm)].filter((m) => begin < 0 || m.index < begin);
  const anchor = preamble.filter((m) => m[1] === 'usepackage').at(-1) ?? preamble.find((m) => m[1] === 'documentclass');
  if (!anchor) return { from: 0, insert: `\\usepackage{${name}}\n` };
  return { from: anchor.index + anchor[0].length, insert: `\n\\usepackage{${name}}` };
}

