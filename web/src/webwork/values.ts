// The MathObjects subset: Real, Formula, List, Interval and Vector values in
// a context (variables and tolerance flags), with WeBWorK's text and TeX forms.
import { evaluate, FormulaError, formulaTex, formulaText, math, parseFormula, type Formula } from './math';
import type { MathNode } from 'mathjs';
import { reduce } from './reduce';

/** The contexts a problem may select with `Context('...')`. */
export const contextNames = ['Numeric', 'Interval', 'Vector'] as const;
export type ContextName = (typeof contextNames)[number];

/** Answer-checking flags, with WeBWorK's defaults. */
export interface Flags {
  tolerance: number;
  tolType: 'relative' | 'absolute';
  /** Below this size, numbers are compared absolutely with `zeroLevelTol`. */
  zeroLevel: number;
  zeroLevelTol: number;
  /** Test points per variable come from this range. */
  limits: [number, number];
  num_points: number;
}

/** A MathObjects context: what formulas may contain and how answers are compared. */
export interface Context {
  name: ContextName;
  variables: string[];
  flags: Flags;
}

const defaultFlags: Flags = { tolerance: 0.001, tolType: 'relative', zeroLevel: 1e-14, zeroLevelTol: 1e-12, limits: [-2, 2], num_points: 5 };

export function createContext(name: ContextName): Context {
  return {
    name,
    variables: name === 'Vector' ? ['x', 'y', 'z'] : ['x'],
    flags: { ...defaultFlags, limits: [...defaultFlags.limits] },
  };
}

export interface Real {
  kind: 'Real';
  value: number;
  context: Context;
}
export interface FormulaValue {
  kind: 'Formula';
  formula: Formula;
  context: Context;
}
export interface List {
  kind: 'List';
  items: MathValue[];
  context: Context;
}
export interface Interval {
  kind: 'Interval';
  left: number;
  right: number;
  leftOpen: boolean;
  rightOpen: boolean;
  context: Context;
}
export interface Vector {
  kind: 'Vector';
  items: (Real | FormulaValue)[];
  context: Context;
  /** Typed as `ai + bj + ck`: always 3 coordinates, so a check may drop zero ones. */
  units?: boolean;
}
/** A point `(a, b)`: in the Vector context, mostly a student's vector typed with the wrong brackets. */
export interface Point {
  kind: 'Point';
  items: (Real | FormulaValue)[];
  context: Context;
}
/** A MathObject. */
export type MathValue = Real | FormulaValue | List | Interval | Vector | Point;

/**
 * Significant digits for showing `value`: WeBWorK's six (`%g`), or more when
 * the context's tolerance is tighter, so a shown answer still checks correct
 * against the exact value.
 */
function significantDigits(value: number, flags: Flags): number {
  const relative = flags.tolType === 'absolute' ? flags.tolerance / Math.abs(value) : flags.tolerance;
  return Math.min(15, Math.max(6, Math.ceil(-Math.log10(relative)) + 2));
}

/** Numbers as WeBWorK prints them; values below `zeroLevelTol` (float noise like `cos(pi/2)`) as 0. */
export function formatNumber(value: number, flags: Flags = defaultFlags): string {
  if (value === Infinity) return 'inf';
  if (value === -Infinity) return '-inf';
  if (Math.abs(value) < flags.zeroLevelTol) return '0';
  const rounded = Number(value.toPrecision(significantDigits(value, flags)));
  return Object.is(rounded, -0) ? '0' : String(rounded);
}

function numberTex(value: number, flags: Flags): string {
  if (!Number.isFinite(value)) return value > 0 ? '\\infty' : '-\\infty';
  return formatNumber(value, flags).replace(/e\+?(-?)(\d+)$/, '\\times 10^{$1$2}');
}

/** The value in calculator syntax, as a correct answer is shown and as Perl interpolates it. */
export function valueText(value: MathValue): string {
  switch (value.kind) {
    case 'Real':
      return formatNumber(value.value, value.context.flags);
    case 'Formula':
      return formulaText(value.formula.node);
    case 'List':
      return value.items.map(valueText).join(', ');
    case 'Interval':
      return `${value.leftOpen ? '(' : '['}${formatNumber(value.left, value.context.flags)}, ${formatNumber(value.right, value.context.flags)}${value.rightOpen ? ')' : ']'}`;
    case 'Vector':
      return `<${value.items.map(valueText).join(', ')}>`;
    case 'Point':
      return `(${value.items.map(valueText).join(', ')})`;
  }
}

/** The value as TeX, for math in the problem text. */
export function valueTex(value: MathValue): string {
  switch (value.kind) {
    case 'Real':
      return numberTex(value.value, value.context.flags);
    case 'Formula':
      return formulaTex(value.formula.node);
    case 'List':
      return value.items.map(valueTex).join(', ');
    case 'Interval':
      return `\\left${value.leftOpen ? '(' : '['}${numberTex(value.left, value.context.flags)}, ${numberTex(value.right, value.context.flags)}\\right${value.rightOpen ? ')' : ']'}`;
    case 'Vector':
      return `\\left\\langle ${value.items.map(valueTex).join(', ')}\\right\\rangle`;
    case 'Point':
      return `\\left(${value.items.map(valueTex).join(', ')}\\right)`;
  }
}

/** `node` as a Formula in those of `variables` it still uses. */
function formulaOf(node: MathNode, variables: readonly string[]): Formula {
  const names = new Set(node.filter((n) => n.type === 'SymbolNode').map((n) => (n as MathNode & { name: string }).name));
  return { node, variables: variables.filter((v) => names.has(v)) };
}

/** `->reduce`: formulas, also inside vectors and lists, with WeBWorK's reduction rules applied. */
export function reduceValue<T extends MathValue>(value: T): T {
  switch (value.kind) {
    case 'Formula': {
      return { ...value, formula: formulaOf(reduce(value.formula.node), value.formula.variables) };
    }
    case 'List':
    case 'Vector':
    case 'Point':
      return { ...value, items: value.items.map(reduceValue) };
  }
  return value;
}

const opening = '([{<';
const closing = ')]}>';

/** Splits at commas outside any brackets; `wraps` tells whether the first bracket closes at the very end. */
function scan(text: string): { parts: string[]; wraps: boolean } {
  const parts: string[] = [];
  let depth = 0;
  let start = 0;
  let wraps = opening.includes(text[0]);
  for (let i = 0; i < text.length; i++) {
    const c = text[i];
    if (opening.includes(c)) depth++;
    else if (closing.includes(c)) {
      depth--;
      if (depth === 0 && i < text.length - 1) wraps = false;
      if (depth < 0) throw new FormulaError(`Unmatched '${c}'`);
    } else if (c === ',' && depth === 0) {
      parts.push(text.slice(start, i));
      start = i + 1;
    }
  }
  if (depth > 0) throw new FormulaError('Missing a closing parenthesis or bracket');
  parts.push(text.slice(start));
  return { parts, wraps };
}

/** Parses a number-valued formula (no variables). */
function constant(text: string, context: Context): number {
  const formula = parseFormula(text, context.variables);
  if (formula.variables.length > 0) throw new FormulaError(`'${text.trim()}' should be a number, not a formula in ${formula.variables.join(', ')}`);
  const value = evaluate(formula.node, {});
  if (!Number.isFinite(value)) throw new FormulaError(`'${text.trim()}' is not defined`);
  return value;
}

function endpoint(text: string, context: Context): number {
  const t = text.trim().toLowerCase();
  if (/^\+?(inf|infinity)$/.test(t)) return Infinity;
  if (/^-(inf|infinity)$/.test(t)) return -Infinity;
  return constant(text, context);
}

/** `(a, b]` and friends, in the Interval context. */
export function makeInterval(text: string, context: Context): Interval {
  const t = text.trim();
  const { parts } = scan(t.slice(1, -1));
  if (!/^[[(]/.test(t) || !/[\])]$/.test(t) || !scan(t).wraps || parts.length !== 2) {
    throw new FormulaError(`'${t}' is not an interval like (a, b]`);
  }
  const interval: Interval = {
    kind: 'Interval',
    left: endpoint(parts[0], context),
    right: endpoint(parts[1], context),
    leftOpen: t[0] === '(',
    rightOpen: t.endsWith(')'),
    context,
  };
  if (interval.left === -Infinity && !interval.leftOpen) throw new FormulaError('Infinite endpoints must be open: use (');
  if (interval.right === Infinity && !interval.rightOpen) throw new FormulaError('Infinite endpoints must be open: use )');
  if (interval.left >= interval.right) throw new FormulaError('The left endpoint must be less than the right endpoint');
  return interval;
}

/** A parsed formula as a MathObject: a Real when it has no variables, unless `formula` is set. */
function scalar(parsed: Formula, text: string, context: Context, formula: boolean): Real | FormulaValue {
  if (formula || parsed.variables.length > 0) return { kind: 'Formula', formula: parsed, context };
  const value = evaluate(parsed.node, {});
  if (!Number.isFinite(value)) throw new FormulaError(`'${text.trim()}' is not defined`);
  return { kind: 'Real', value, context };
}

/** A number or formula; a formula without variables becomes a Real unless `formula` is set. */
export function makeScalar(text: string, context: Context, formula = false): Real | FormulaValue {
  return scalar(parseFormula(text, context.variables), text, context, formula);
}

/** Whether the context has vectors and points (WeBWorK's Vector context and those built on it). */
const hasVectors = (context: Context) => context.name === 'Vector';

export function makeVector(items: (Real | FormulaValue)[], context: Context): Vector {
  if (!hasVectors(context)) throw new FormulaError("Vectors need Context('Vector')");
  if (items.length === 0) throw new FormulaError('A vector needs at least one coordinate');
  return { kind: 'Vector', items, context };
}

const units = ['i', 'j', 'k'];

/**
 * `3i - 2j + k` in the Vector context, as WeBWorK reads it: i, j and k (when
 * not declared as variables) are the unit vectors, combined linearly. Null
 * when the text uses none of them.
 */
function unitVector(text: string, context: Context, asTyped: boolean): Vector | null {
  const free = units.filter((u) => !context.variables.includes(u));
  if (free.length === 0 || !free.some((u) => text.includes(u))) return null;
  const parsed = parseFormula(text, [...context.variables, ...free]);
  if (!free.some((u) => parsed.variables.includes(u))) return null;
  const variables = parsed.variables.filter((v) => !free.includes(v));
  const at = (coefficients: number[], base: number) => {
    const scope = Object.fromEntries(variables.map((v, n) => [v, base + n / 7]));
    free.forEach((u) => (scope[u] = coefficients[units.indexOf(u)]));
    return evaluate(parsed.node, scope);
  };
  // A linear combination of i, j, k is additive and homogeneous; anything else (i*j, i^2, sin(i)) is not a vector.
  for (const base of [0.37, 1.21]) {
    const axes = [0, 1, 2].map((axis) => at([0, 1, 2].map((n) => (n === axis ? 1 : 0)), base));
    const linear =
      Math.abs(at([0, 0, 0], base)) < 1e-9 &&
      axes.every((value, axis) => Math.abs(at([0, 1, 2].map((n) => (n === axis ? 2 : 0)), base) - 2 * value) <= 1e-9 * (1 + Math.abs(value))) &&
      Math.abs(at([1, 1, 1], base) - axes.reduce((a, b) => a + b, 0)) <= 1e-9 * (1 + axes.reduce((a, b) => a + Math.abs(b), 0));
    if (!linear && axes.every(Number.isFinite)) throw new FormulaError('i, j and k can only be combined linearly, like 3i - 2j + k');
  }
  const items = [0, 1, 2].map((axis) => {
    const node = reduce(parsed.node.transform((n) => {
      const name = (n as typeof n & { name?: string }).name;
      return n.type === 'SymbolNode' && name !== undefined && free.includes(name) ? new math.ConstantNode(units.indexOf(name) === axis ? 1 : 0) : n;
    }));
    return scalar(formulaOf(node, variables), text, context, asTyped);
  });
  return { ...makeVector(items, context), units: true };
}

/**
 * Parses `text` the way `Compute` does: vectors, intervals, lists, then
 * formulas. With `asTyped`, constant formulas stay formulas (for previews).
 */
export function compute(text: string, context: Context, asTyped = false): MathValue {
  const t = text.trim();
  if (!t) throw new FormulaError('The answer is empty');
  const { parts, wraps } = scan(t);
  if (t.startsWith('<') && t.endsWith('>') && wraps) {
    if (context.name !== 'Vector') throw new FormulaError("'<' is not allowed here (vectors need the Vector context)");
    return makeVector(scan(t.slice(1, -1)).parts.map((p) => makeScalar(p, context, asTyped)), context);
  }
  if (context.name === 'Interval' && /^[[(]/.test(t) && /[\])]$/.test(t) && wraps && scan(t.slice(1, -1)).parts.length === 2) {
    return makeInterval(t, context);
  }
  if (hasVectors(context) && t.startsWith('(') && t.endsWith(')') && wraps) {
    const coordinates = scan(t.slice(1, -1)).parts;
    if (coordinates.length > 1) return { kind: 'Point', items: coordinates.map((p) => makeScalar(p, context, asTyped)), context };
  }
  if (parts.length > 1) return { kind: 'List', items: parts.map((p) => compute(p, context, asTyped)), context };
  return (hasVectors(context) && unitVector(t, context, asTyped)) || makeScalar(t, context, asTyped);
}
