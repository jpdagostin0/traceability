import type * as Ast from '@unified-latex/unified-latex-types';
import { environmentInfo, macroInfo } from '@unified-latex/unified-latex-ctan';
import { unifiedLatexToHast, type PluginOptions } from '@unified-latex/unified-latex-to-hast';
import {
  parseMathMinimal,
  parseMinimal,
  unifiedLatexProcessAtLetterAndExplMacros,
  unifiedLatexProcessMacrosAndEnvironmentsWithMathReparse,
} from '@unified-latex/unified-latex-util-parse';
import { printRaw } from '@unified-latex/unified-latex-util-print-raw';
import { unifiedLatexTrimEnvironmentContents, unifiedLatexTrimRoot } from '@unified-latex/unified-latex-util-trim';
import { visit } from '@unified-latex/unified-latex-util-visit';
import type { Root } from 'hast';
import { unified, type Plugin } from 'unified';
import { outline } from './outline';
import { replacements } from './replacements';
import { theoremSignatures } from './theorems';

type MacroInfo = Record<string, { signature?: string; renderInfo?: { inMathMode?: boolean } }>;

const macros: MacroInfo = {
  ptime: { signature: '' },
  pvolume: { signature: '' },
  parea: { signature: '' },
  ptrack: { signature: 'm' },
  pview: { signature: 'o' },
  pgproblem: { signature: 'm' },
  at: { signature: 'm' },
  atsection: { signature: 'o m' },
  includegraphics: { signature: 's o m' },
  textsc: { signature: 'm' },
  textup: { signature: 'm' },
  textnormal: { signature: 'm' },
  multicolumn: { signature: 'm m m' },
  toprule: { signature: 'o' },
  midrule: { signature: 'o' },
  bottomrule: { signature: 'o' },
  cline: { signature: 'm' },
  newtheorem: { signature: 's m o m o' },
  theoremstyle: { signature: 'm' },
  qedhere: { signature: '' },
};

const allMacros = Object.assign({}, ...Object.values(macroInfo), macros) as MacroInfo;
const allEnvironments = Object.assign({}, ...Object.values(environmentInfo), theoremSignatures) as MacroInfo;

/** Environments whose body is math (`bmatrix`, `cases`, `aligned`, ...). */
const mathEnvironments = new Set(
  Object.entries(allEnvironments)
    .filter(([, info]) => info.renderInfo?.inMathMode === true)
    .map(([name]) => name),
);

/** unified-latex's test: text mode leaves multi-character strings and `^`/`_` as strings. */
function parsedInMathMode(nodes: Ast.Node[]): boolean {
  return !nodes.some((n) => n.type === 'string' && (n.content.length > 1 || n.content === '^' || n.content === '_'));
}

/**
 * Reparses the bodies of math environments in math mode BEFORE macro
 * arguments are attached. The grammar reads an environment inside `$...$`
 * (a `bmatrix`) as text, where `12` is one string; unified-latex then
 * attaches `\frac`'s arguments to those tokens (`\frac12 & 0` became
 * `\frac{12}{&}`) and only afterwards reparses, too late. Math mode splits
 * `12` into digits, as TeX reads them.
 */
const reparseMathEnvironments: Plugin<[], Ast.Root> = () => (tree) => {
  visit(tree, (node) => {
    if (node.type !== 'environment' || !mathEnvironments.has(printRaw(node.env))) return;
    if (!parsedInMathMode(node.content)) node.content = parseMathMinimal(printRaw(node.content));
  });
};

// unified-latex is typed against an older major of unified; its transformers are compatible.
const plugin = <T extends unknown[]>(p: unknown) => p as Plugin<T, Ast.Root>;

/** unified-latex's `unifiedLatexFromString` steps, with the math reparse first. */
const process = unified()
  .use(plugin(unifiedLatexProcessAtLetterAndExplMacros))
  .use(reparseMathEnvironments)
  .use(plugin<[object]>(unifiedLatexProcessMacrosAndEnvironmentsWithMathReparse), {
    macros: allMacros,
    environments: allEnvironments,
  })
  .use(plugin(unifiedLatexTrimEnvironmentContents))
  .use(plugin(unifiedLatexTrimRoot))
  .freeze();

/** Parses LaTeX to unified-latex's AST (macro arguments attached). */
export function parseLatex(source: string): Ast.Root {
  return process.runSync(parseMinimal(source) as Ast.Root) as Ast.Root;
}

const toHast = unifiedLatexToHast as unknown as Plugin<[PluginOptions], Ast.Root, Root>;

/** Parses a LaTeX document and converts it to an HTML tree; math is left as TeX for KaTeX. */
export function latexToHast(source: string): Root {
  const ast = parseLatex(source);
  const info = outline(ast);
  return unified().use(toHast, replacements(info) as PluginOptions).runSync(ast);
}
