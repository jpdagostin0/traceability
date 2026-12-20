// amsthm-style blocks: definition, theorem, ... and proof. Built in, so a
// chapter needs no \newtheorem (which is accepted and ignored).
import type * as Ast from '@unified-latex/unified-latex-types';
import { envName } from './ast';

/** Numbered environments and the word their head prints; one counter, per section. */
export const theoremKinds: Record<string, string> = {
  definition: 'Definition',
  theorem: 'Theorem',
  proposition: 'Proposition',
  lemma: 'Lemma',
  corollary: 'Corollary',
  example: 'Example',
};

/** Unnumbered blocks (and the starred forms of the numbered ones). */
export const plainTheoremKinds: Record<string, string> = {
  remark: 'Remark',
  note: 'Note',
  proof: 'Proof',
};

/** Every environment name handled here, starred forms included. */
export const theoremEnvironments = new Set([
  ...Object.keys(theoremKinds),
  ...Object.keys(theoremKinds).map((k) => `${k}*`),
  ...Object.keys(plainTheoremKinds),
]);

/** The kind (`theorem`) of a theorem-like environment, and whether it is numbered. */
export function theoremKind(env: Ast.Environment): { kind: string; word: string; numbered: boolean } | null {
  const name = envName(env);
  const base = name.replace(/\*$/, '');
  if (!theoremEnvironments.has(name)) return null;
  const word = theoremKinds[base] ?? plainTheoremKinds[base];
  return { kind: base, word, numbered: base in theoremKinds && !name.endsWith('*') };
}

/** The `[...]` note after `\begin{theorem}`, if any. */
export function theoremNote(env: Ast.Environment): Ast.Node[] | null {
  const arg = env.args?.find((a) => a.openMark === '[' && a.content.length > 0);
  return arg ? arg.content : null;
}

/** Parser signatures: every theorem-like environment takes an optional note. */
export const theoremSignatures = Object.fromEntries([...theoremEnvironments].map((name) => [name, { signature: 'o' }]));
