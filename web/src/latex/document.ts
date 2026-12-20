import type * as Ast from '@unified-latex/unified-latex-types';
import { unifiedLatexToHast, type PluginOptions } from '@unified-latex/unified-latex-to-hast';
import { getParser } from '@unified-latex/unified-latex-util-parse';
import type { Root } from 'hast';
import { unified, type Plugin } from 'unified';
import { outline } from './outline';
import { replacements } from './replacements';
import { theoremSignatures } from './theorems';

const parser = getParser({
  macros: {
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
  },
  environments: theoremSignatures,
});

// unified-latex is typed against an older major of unified; the plugin itself is compatible.
const toHast = unifiedLatexToHast as unknown as Plugin<[PluginOptions], Ast.Root, Root>;

/** Parses a LaTeX document and converts it to an HTML tree; math is left as TeX for KaTeX. */
export function latexToHast(source: string): Root {
  const ast = parser.parse(source);
  const info = outline(ast);
  return unified().use(toHast, replacements(info) as PluginOptions).runSync(ast);
}
