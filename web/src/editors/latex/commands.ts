/** A LaTeX command offered by completion, written without its backslash. */
export interface LatexCommand {
  name: string;
  /** Argument placeholders, inserted as `{...}` groups. */
  args?: string[];
  detail: string;
  info?: string;
}

const greek = [
  'alpha', 'beta', 'gamma', 'delta', 'epsilon', 'varepsilon', 'zeta', 'eta', 'theta', 'vartheta',
  'iota', 'kappa', 'lambda', 'mu', 'nu', 'xi', 'pi', 'varpi', 'rho', 'varrho', 'sigma', 'varsigma',
  'tau', 'upsilon', 'phi', 'varphi', 'chi', 'psi', 'omega',
  'Gamma', 'Delta', 'Theta', 'Lambda', 'Xi', 'Pi', 'Sigma', 'Upsilon', 'Phi', 'Psi', 'Omega',
];

const symbols = [
  'infty', 'partial', 'nabla', 'cdot', 'times', 'div', 'pm', 'mp', 'leq', 'geq', 'neq', 'approx',
  'equiv', 'sim', 'propto', 'to', 'mapsto', 'rightarrow', 'leftarrow', 'Rightarrow', 'Leftrightarrow',
  'in', 'notin', 'subset', 'subseteq', 'cup', 'cap', 'emptyset', 'forall', 'exists', 'circ', 'degree',
  'ldots', 'cdots', 'vdots', 'ddots', 'quad', 'qquad',
];

const operators = ['sum', 'prod', 'int', 'iint', 'oint', 'lim', 'sin', 'cos', 'tan', 'arcsin', 'arccos', 'arctan',
  'sinh', 'cosh', 'tanh', 'log', 'ln', 'exp', 'max', 'min', 'sup', 'inf', 'det'];

/** Commands with their arguments, grouped by what they are for. */
export const latexCommands: LatexCommand[] = [
  { name: 'documentclass', args: ['article'], detail: 'preamble' },
  { name: 'usepackage', args: ['package'], detail: 'preamble' },
  { name: 'title', args: ['title'], detail: 'title block' },
  { name: 'author', args: ['author'], detail: 'title block' },
  { name: 'date', args: ['date'], detail: 'title block' },
  { name: 'maketitle', detail: 'title block' },
  { name: 'tableofcontents', detail: 'structure' },
  { name: 'part', args: ['title'], detail: 'sectioning' },
  { name: 'section', args: ['title'], detail: 'sectioning' },
  { name: 'section*', args: ['title'], detail: 'sectioning, unnumbered' },
  { name: 'subsection', args: ['title'], detail: 'sectioning' },
  { name: 'subsection*', args: ['title'], detail: 'sectioning, unnumbered' },
  { name: 'subsubsection', args: ['title'], detail: 'sectioning' },
  { name: 'paragraph', args: ['title'], detail: 'sectioning' },
  { name: 'label', args: ['key'], detail: 'cross-reference' },
  { name: 'ref', args: ['key'], detail: 'cross-reference' },
  { name: 'eqref', args: ['key'], detail: 'cross-reference' },
  { name: 'cite', args: ['key'], detail: 'cross-reference' },
  { name: 'footnote', args: ['text'], detail: 'text' },
  { name: 'href', args: ['url', 'text'], detail: 'text' },
  { name: 'url', args: ['url'], detail: 'text' },
  { name: 'item', detail: 'list item' },
  { name: 'emph', args: ['text'], detail: 'text style' },
  { name: 'textbf', args: ['text'], detail: 'text style' },
  { name: 'textit', args: ['text'], detail: 'text style' },
  { name: 'texttt', args: ['text'], detail: 'text style' },
  { name: 'textsc', args: ['text'], detail: 'text style' },
  { name: 'underline', args: ['text'], detail: 'text style' },
  { name: 'newline', detail: 'text' },
  { name: 'frac', args: ['num', 'den'], detail: 'math' },
  { name: 'dfrac', args: ['num', 'den'], detail: 'math' },
  { name: 'sqrt', args: ['x'], detail: 'math' },
  { name: 'text', args: ['text'], detail: 'math' },
  { name: 'mathrm', args: ['x'], detail: 'math font' },
  { name: 'mathbf', args: ['x'], detail: 'math font' },
  { name: 'mathbb', args: ['R'], detail: 'math font' },
  { name: 'mathcal', args: ['x'], detail: 'math font' },
  { name: 'operatorname', args: ['name'], detail: 'math' },
  { name: 'hat', args: ['x'], detail: 'accent' },
  { name: 'bar', args: ['x'], detail: 'accent' },
  { name: 'vec', args: ['x'], detail: 'accent' },
  { name: 'dot', args: ['x'], detail: 'accent' },
  { name: 'tilde', args: ['x'], detail: 'accent' },
  { name: 'overline', args: ['x'], detail: 'accent' },
  { name: 'left', detail: 'delimiter' },
  { name: 'right', detail: 'delimiter' },
  ...operators.map((name) => ({ name, detail: 'operator' })),
  ...symbols.map((name) => ({ name, detail: 'symbol' })),
  ...greek.map((name) => ({ name, detail: 'Greek letter' })),
];

/** Macros bound to the running scene. */
export const sceneMacros: LatexCommand[] = [
  { name: 'ptime', detail: 'scene', info: 'Current timeline time, in seconds.' },
  { name: 'pvolume', detail: 'scene', info: 'Volume measured from the current frame.' },
  { name: 'parea', detail: 'scene', info: 'Surface area measured from the current frame.' },
  { name: 'ptrack', args: ['name'], detail: 'scene', info: 'Current value of the track declared with this name.' },
  { name: 'at', args: ['seconds'], detail: 'scene', info: 'The scene time this passage belongs to: a chip that plays from there.' },
  { name: 'atsection', args: ['section'], detail: 'scene', info: 'The timeline section this passage belongs to, by name; \\atsection[2]{name} is the second section of that name.' },
];

/** An environment offered by `\begin` completion. */
export interface LatexEnvironment {
  name: string;
  detail: string;
  /** Snippet for the body, `\t` marking one indent level. */
  body?: string;
  /** Snippet right after `\begin{name}`, such as a column spec. */
  args?: string;
}

/** Environments offered after `\\begin{`. */
export const latexEnvironments: LatexEnvironment[] = [
  { name: 'document', detail: 'document body' },
  { name: 'abstract', detail: 'text' },
  { name: 'equation', detail: 'numbered equation' },
  { name: 'equation*', detail: 'equation' },
  { name: 'align', detail: 'aligned equations', body: '\t${a} &= ${b} \\\\\n\t${c} &= ${d}' },
  { name: 'align*', detail: 'aligned equations', body: '\t${a} &= ${b} \\\\\n\t${c} &= ${d}' },
  { name: 'gather', detail: 'centred equations' },
  { name: 'split', detail: 'inside an equation' },
  { name: 'cases', detail: 'math', body: '\t${a} & ${condition} \\\\\n\t${b} & ${otherwise}' },
  { name: 'matrix', detail: 'math' },
  { name: 'pmatrix', detail: 'math, parentheses' },
  { name: 'bmatrix', detail: 'math, brackets' },
  { name: 'itemize', detail: 'bulleted list', body: '\t\\item ${}' },
  { name: 'enumerate', detail: 'numbered list', body: '\t\\item ${}' },
  { name: 'description', detail: 'labelled list', body: '\t\\item[${label}] ${}' },
  { name: 'center', detail: 'text' },
  { name: 'quote', detail: 'text' },
  { name: 'exercise', detail: 'question box', body: '\t${question}\n\t\\begin{hint}${}\\end{hint}\n\t\\begin{solution}${}\\end{solution}' },
  { name: 'tabular', detail: 'table', args: '{${cc}}', body: '\t${a} & ${b} \\\\' },
  { name: 'verbatim', detail: 'text' },
];
