// Runs the statements of a problem: PG's randomisation, the MathObjects
// constructors and the context methods of the supported subset.
import { equalNumbers } from './check';
import { evaluate, FormulaError } from './math';
import { addMatrices, determinant, inverse, multiplyMatrices, scaleMatrix, transpose } from './matrix';
import { parseExpression, PGError, type Arg, type Expr, type Statement } from './perl';
import { pgListRandom, pgNonZeroRandom, pgRandom } from './random';
import {
  compute,
  contextNames,
  createContext,
  makeInterval,
  makeMatrix,
  makeScalar,
  makeVector,
  reduceValue,
  valueTex,
  valueText,
  type Context,
  type ContextName,
  type FormulaValue,
  type Matrix,
  type MathValue,
  type Real,
} from './values';

/** Handles for `Context()`, `Context()->variables` and `Context()->flags`. */
type Handle = { kind: 'context' | 'variables' | 'flags'; context: Context } | { kind: 'beginproblem' };

/** A reference to an anonymous array, `[1, 2]`: what `Matrix([[1, 2], [3, 4]])` takes. */
export interface ArrayRef {
  kind: 'arrayRef';
  items: Scalar[];
}

/** A Perl scalar of the subset. */
export type Scalar = number | string | MathValue | Handle | ArrayRef;

/** The macro files a problem may load; everything they provide that the subset supports is built in. */
export const macroFiles = new Set(['PGstandard.pl', 'PGML.pl', 'MathObjects.pl', 'PGcourse.pl']);

const unsupportedCalls: Record<string, string> = {
  ANS: 'use PGML answer blanks [_]{$answer} instead of ANS()',
  NAMED_ANS: 'use PGML answer blanks [_]{$answer}',
  ans_rule: 'use PGML answer blanks [_]{$answer}',
  BEGIN_TEXT: 'use BEGIN_PGML ... END_PGML instead',
  SOLUTION: 'use BEGIN_PGML_SOLUTION ... END_PGML_SOLUTION instead',
  HINT: 'use BEGIN_PGML_HINT ... END_PGML_HINT instead',
};

const perlMath: Record<string, (x: number) => number> = {
  sqrt: Math.sqrt,
  abs: Math.abs,
  sin: Math.sin,
  cos: Math.cos,
  exp: Math.exp,
  log: Math.log,
  int: Math.trunc,
};

/** Perl's truth: 0, '', '0' are false; a Real is false when it is 0. */
function truthy(value: Scalar): boolean {
  if (typeof value === 'number') return value !== 0;
  if (typeof value === 'string') return value !== '' && value !== '0';
  return value.kind !== 'Real' || value.value !== 0;
}

/** Comparison operators by what they make of the sign of left - right. */
const numberComparisons: Record<string, (sign: number) => boolean> = {
  '==': (s) => s === 0,
  '!=': (s) => s !== 0,
  '<': (s) => s < 0,
  '>': (s) => s > 0,
  '<=': (s) => s <= 0,
  '>=': (s) => s >= 0,
};
const stringComparisons: Record<string, (sign: number) => boolean> = {
  eq: numberComparisons['=='],
  ne: numberComparisons['!='],
  lt: numberComparisons['<'],
  gt: numberComparisons['>'],
  le: numberComparisons['<='],
  ge: numberComparisons['>='],
};

const isMath = (value: Scalar): value is MathValue =>
  typeof value === 'object' && ['Real', 'Formula', 'List', 'Interval', 'Vector', 'Point', 'Matrix'].includes(value.kind);

/** Perl's number formatting (15 significant digits). */
export function perlNumber(value: number): string {
  return String(Number(value.toPrecision(15)));
}

/** The interpreter state of one run of a problem. */
export class Interpreter {
  readonly variables = new Map<string, Scalar>();
  readonly arrays = new Map<string, Scalar[]>();
  context: Context = createContext('Numeric');
  documentStarted = false;
  documentEnded = false;

  constructor(private readonly random: () => number) {}

  run(statements: Statement[]) {
    for (const statement of statements) {
      if (this.documentEnded) throw new PGError('code after ENDDOCUMENT()', statement.line);
      if (!this.documentStarted && !(statement.type === 'expr' && statement.value.type === 'call' && statement.value.name === 'DOCUMENT')) {
        throw new PGError('the problem must start with DOCUMENT();', statement.line);
      }
      this.execute(statement);
    }
  }

  private execute(statement: Statement) {
    switch (statement.type) {
      case 'assign':
        this.variables.set(statement.name, this.evaluate(statement.value));
        break;
      case 'assignArray':
        this.arrays.set(statement.name, this.evaluateList(statement.value));
        break;
      case 'assignElement': {
        const items = this.arrays.get(statement.name) ?? [];
        const index = this.index(items, statement.index, statement.line);
        if (index < 0) throw new PGError(`$${statement.name}[...] is before the start of @${statement.name}`, statement.line);
        const value = this.evaluate(statement.value);
        // Perl grows the array; the gap would be undef, which the subset has not got.
        if (index > items.length) throw new PGError(`@${statement.name} has no element ${items.length} yet`, statement.line);
        items[index] = value;
        this.arrays.set(statement.name, items);
        break;
      }
      case 'if': {
        const branch = statement.branches.find((b) => truthy(this.evaluate(b.test)));
        for (const inner of branch?.body ?? statement.otherwise ?? []) this.execute(inner);
        break;
      }
      case 'expr':
        this.evaluate(statement.value);
    }
  }

  /** Evaluates the source of one Perl expression. */
  evaluateSource(source: string, line: number): Scalar {
    return this.evaluate(parseExpression(source, line));
  }

  variable(name: string, line: number): Scalar {
    const value = this.variables.get(name);
    if (value === undefined) throw new PGError(`$${name} is not defined`, line);
    return value;
  }

  /** The scalar as Perl prints it in a string or PGML text. */
  text(value: Scalar, line: number): string {
    if (typeof value === 'number') return perlNumber(value);
    if (typeof value === 'string') return value;
    if (isMath(value)) return valueText(value);
    throw new PGError('this value cannot be printed', line);
  }

  /** The scalar inside math: MathObjects as TeX, anything else as text. */
  tex(value: Scalar, line: number): string {
    return isMath(value) ? valueTex(value) : this.text(value, line);
  }

  /** The scalar as a MathObject: what an answer blank or `Compute` takes. */
  toMath(value: Scalar, line: number): MathValue {
    if (typeof value === 'number') return { kind: 'Real', value, context: this.context };
    if (typeof value === 'string') return this.parse(() => compute(value, this.context), line);
    if (isMath(value)) return value;
    throw new PGError('expected a number, a string or a MathObject', line);
  }

  private parse<T>(make: () => T, line: number): T {
    try {
      return make();
    } catch (error) {
      if (error instanceof FormulaError) throw new PGError(error.message, line);
      throw error;
    }
  }

  private number(value: Scalar, line: number): number {
    if (typeof value === 'number') return value;
    if (typeof value === 'string' && /^\s*[-+]?(\d+\.?\d*|\.\d+)([eE][-+]?\d+)?\s*$/.test(value)) return Number(value);
    if (typeof value === 'object' && value.kind === 'Real') return value.value;
    throw new PGError('expected a number', line);
  }

  private array(name: string, line: number): Scalar[] {
    const items = this.arrays.get(name);
    if (items === undefined) throw new PGError(`@${name} is not defined`, line);
    return items;
  }

  /** The position `index` selects in `items`, counting negative indices from the end as Perl does. */
  private index(items: Scalar[], index: Expr, line: number): number {
    const at = this.number(this.evaluate(index), line);
    if (!Number.isInteger(at)) throw new PGError('an array index must be a whole number', line);
    return at < 0 ? items.length + at : at;
  }

  element(name: string, index: Expr, line: number): Scalar {
    const items = this.array(name, line);
    const value = items[this.index(items, index, line)];
    if (value === undefined) throw new PGError(`$${name}[...] is past the end of @${name} (${items.length} elements)`, line);
    return value;
  }

  /** Double-quoted strings: `$name`, `${name}`, `$name[i]` with a number or scalar index, `\n` and `\t`. */
  private interpolate(text: string, line: number): string {
    const escapes: Record<string, string> = { n: '\n', t: '\t' };
    return text.replace(
      /\\(.)|\$\{(\w+)\}|\$(\w+)(?:\[(-?\d+|\$\w+)\]|(\{))?/g,
      (_, escaped: string, braced: string, name: string, index: string, hash: string) => {
        if (escaped !== undefined) return escapes[escaped] ?? escaped;
        if (hash) throw new PGError(`"$${name}{" reads a hash element, which is not supported; write \${${name}}{`, line);
        if (index !== undefined) return this.text(this.element(name, parseExpression(index, line), line), line);
        return this.text(this.variable(braced ?? name, line), line);
      },
    );
  }

  /** `expr` in list context: arrays, lists and ranges flatten into their elements. */
  evaluateList(expr: Expr): Scalar[] {
    switch (expr.type) {
      case 'array':
        return [...this.array(expr.name, expr.line)];
      case 'list':
        return expr.items.flatMap((item) => this.evaluateList(item));
      case 'range': {
        const [from, to] = [expr.from, expr.to].map((e) => this.number(this.evaluate(e), expr.line));
        if (!Number.isInteger(from) || !Number.isInteger(to)) throw new PGError('a range a..b needs whole numbers', expr.line);
        return Array.from({ length: Math.max(0, to - from + 1) }, (_, n) => from + n);
      }
      default:
        return [this.evaluate(expr)];
    }
  }

  evaluate(expr: Expr): Scalar {
    switch (expr.type) {
      case 'number':
        return expr.value;
      case 'string':
        return expr.interpolate ? this.interpolate(expr.value, expr.line) : expr.value.replace(/\\([\\'])/g, '$1');
      case 'variable':
        return this.variable(expr.name, expr.line);
      case 'array':
        return this.array(expr.name, expr.line).length;
      case 'lastIndex':
        return this.array(expr.name, expr.line).length - 1;
      case 'element':
        return this.element(expr.name, expr.index, expr.line);
      case 'list': {
        // Perl's comma operator: a list in scalar context is its last item.
        const items = this.evaluateList(expr);
        if (items.length === 0) throw new PGError('an empty list has no value here', expr.line);
        return items[items.length - 1];
      }
      case 'range':
        throw new PGError('a range a..b only makes sense in a list', expr.line);
      case 'arrayRef':
        return { kind: 'arrayRef', items: expr.items.flatMap((item) => this.evaluateList(item)) };
      case 'negate':
        return this.arithmetic('-', 0, this.evaluate(expr.operand), expr.line);
      case 'not':
        return truthy(this.evaluate(expr.operand)) ? '' : 1;
      case 'logical': {
        const left = this.evaluate(expr.left);
        return truthy(left) === (expr.op === '||') ? left : this.evaluate(expr.right);
      }
      case 'conditional':
        return this.evaluate(truthy(this.evaluate(expr.test)) ? expr.then : expr.otherwise);
      case 'binary': {
        const left = this.evaluate(expr.left);
        const right = this.evaluate(expr.right);
        if (expr.op === '.') return this.text(left, expr.line) + this.text(right, expr.line);
        if (expr.op in stringComparisons) {
          const [a, b] = [this.text(left, expr.line), this.text(right, expr.line)];
          return stringComparisons[expr.op](a < b ? -1 : a > b ? 1 : 0) ? 1 : '';
        }
        if (expr.op in numberComparisons) return this.compare(expr.op, left, right, expr.line) ? 1 : '';
        return this.arithmetic(expr.op, left, right, expr.line);
      }
      case 'call':
        return this.call(expr.name, expr.args, expr.line);
      case 'method':
        return this.method(this.evaluate(expr.target), expr.name, expr.args, expr.line);
    }
  }

  /** `==`, `<`, ...: exact on Perl numbers, fuzzy (the context's tolerance) when a Real takes part, as MathObjects overloads them. */
  private compare(op: string, left: Scalar, right: Scalar, line: number): boolean {
    const real = (value: Scalar) => typeof value === 'object' && value.kind === 'Real';
    const a = this.number(left, line);
    const b = this.number(right, line);
    const context = [left, right].find(real) as Real | undefined;
    const sign = context && equalNumbers(b, a, context.context) ? 0 : Math.sign(a - b);
    return numberComparisons[op](sign);
  }

  /** Numbers combine as numbers; a MathObject operand makes the result a MathObject, as MathObjects overloads do. */
  private arithmetic(op: string, left: Scalar, right: Scalar, line: number): Scalar {
    const matrix = (value: Scalar): value is Matrix => typeof value === 'object' && value.kind === 'Matrix';
    if (matrix(left) || matrix(right)) return this.parse(() => this.matrixArithmetic(op, left, right, line), line);
    if (!isMath(left) && !isMath(right)) {
      const a = this.number(left, line);
      const b = this.number(right, line);
      switch (op) {
        case '+':
          return a + b;
        case '-':
          return a - b;
        case '*':
          return a * b;
        case '/':
          if (b === 0) throw new PGError('division by zero', line);
          return a / b;
        case '%':
          return a % b;
        case '**':
          return a ** b;
      }
    }
    const operand = (value: Scalar) => {
      const math = this.toMath(value, line);
      if (math.kind !== 'Real' && math.kind !== 'Formula') throw new PGError(`cannot use '${op}' on a ${math.kind}`, line);
      return math;
    };
    const a = operand(left);
    const b = operand(right);
    const symbol = op === '**' ? '^' : op;
    const text = `(${valueText(a)}) ${symbol} (${valueText(b)})`;
    const formula = a.kind === 'Formula' || b.kind === 'Formula';
    const context = a.kind === 'Formula' ? a.context : b.context;
    if (a.kind === 'Real' && b.kind === 'Real' && op !== '%') {
      return { kind: 'Real', value: this.arithmetic(op, a.value, b.value, line) as number, context };
    }
    return this.parse(() => makeScalar(text, context, formula), line);
  }

  /** Positional arguments in list context: arrays flatten, as in `list_random(@a)`. */
  /** `A + B`, `A - B`, `A * B`, `k * A`, `A * k`, `A / k` on numeric matrices. */
  private matrixArithmetic(op: string, left: Scalar, right: Scalar, line: number): Matrix {
    const asMatrix = (value: Scalar) => (typeof value === 'object' && value.kind === 'Matrix' ? value : null);
    const [a, b] = [asMatrix(left), asMatrix(right)];
    if (a && b && (op === '+' || op === '-')) return addMatrices(a, b, op === '+' ? 1 : -1);
    if (a && b && op === '*') return multiplyMatrices(a, b);
    if (a && !b && (op === '*' || op === '/')) {
      const k = this.number(right, line);
      if (op === '/' && k === 0) throw new PGError('division by zero', line);
      return scaleMatrix(a, op === '*' ? k : 1 / k);
    }
    if (b && !a && op === '*') return scaleMatrix(b, this.number(left, line));
    // Unary minus arrives as 0 - A.
    if (b && left === 0 && op === '-') return scaleMatrix(b, -1);
    throw new PGError(`cannot use '${op}' on these matrix operands`, line);
  }

  private positional(args: Arg[], name: string, line: number): Scalar[] {
    if (args.some((a) => a.key !== undefined)) throw new PGError(`${name}() takes no named arguments`, line);
    return args.flatMap((a) => this.evaluateList(a.value));
  }

  private call(name: string, args: Arg[], line: number): Scalar {
    if (name in unsupportedCalls) throw new PGError(`${name} is not supported: ${unsupportedCalls[name]}`, line);
    const values = () => this.positional(args, name, line);
    const numbers = () => values().map((v) => this.number(v, line));
    const one = () => {
      const all = values();
      if (all.length !== 1) throw new PGError(`${name}() takes one argument`, line);
      return all[0];
    };
    switch (name) {
      case 'DOCUMENT':
        if (this.documentStarted) throw new PGError('DOCUMENT() appears twice', line);
        this.documentStarted = true;
        return '';
      case 'ENDDOCUMENT':
        this.documentEnded = true;
        return '';
      case 'loadMacros':
        for (const file of values()) {
          if (typeof file !== 'string' || !macroFiles.has(file)) {
            throw new PGError(`macro file ${String(file)} is not supported (only ${[...macroFiles].join(', ')})`, line);
          }
        }
        return '';
      case 'beginproblem':
        return { kind: 'beginproblem' };
      case 'TEXT': {
        const [value] = values();
        if (typeof value !== 'object' || value.kind !== 'beginproblem') throw new PGError('only TEXT(beginproblem()) is supported; write text in PGML', line);
        return '';
      }
      case 'Context': {
        const [named] = values();
        if (named !== undefined) {
          if (typeof named !== 'string' || !contextNames.includes(named as ContextName)) {
            throw new PGError(`context ${String(named)} is not supported (only ${contextNames.join(', ')})`, line);
          }
          this.context = createContext(named as ContextName);
        }
        return { kind: 'context', context: this.context };
      }
      case 'random': {
        const [begin, end, step] = numbers();
        return this.parse(() => pgRandom(this.random, begin, end, step), line);
      }
      case 'non_zero_random': {
        const [begin, end, step] = numbers();
        return this.parse(() => pgNonZeroRandom(this.random, begin, end, step), line);
      }
      case 'list_random':
        return this.parse(() => pgListRandom(this.random, values()), line);
      case 'scalar': {
        if (args.length !== 1 || args[0].key !== undefined) throw new PGError('scalar() takes one argument', line);
        return this.evaluate(args[0].value);
      }
      case 'join': {
        const [separator, ...items] = values();
        if (separator === undefined) throw new PGError('join() needs a separator', line);
        return items.map((item) => this.text(item, line)).join(this.text(separator, line));
      }
      case 'Compute':
        return this.toMath(one(), line);
      case 'Real': {
        const value = this.toMath(one(), line);
        if (value.kind !== 'Real') throw new PGError(`Real() got ${value.kind === 'Formula' ? 'a formula' : `a ${value.kind}`}`, line);
        return value;
      }
      case 'Formula': {
        const value = one();
        const text = this.text(value, line);
        return this.parse(() => makeScalar(text, this.context, true), line);
      }
      case 'List': {
        const all = values();
        const items = all.length === 1 && typeof all[0] === 'string' ? (() => {
          const parsed = this.toMath(all[0], line);
          return parsed.kind === 'List' ? parsed.items : [parsed];
        })() : all.map((v) => this.toMath(v, line));
        return { kind: 'List', items, context: this.context };
      }
      case 'Interval': {
        if (this.context.name !== 'Interval') throw new PGError("Interval() needs Context('Interval')", line);
        return this.parse(() => makeInterval(this.text(one(), line), this.context), line);
      }
      case 'Vector': {
        const all = values();
        if (all.length === 1 && typeof all[0] === 'string') {
          const parsed = this.toMath(all[0], line);
          if (parsed.kind !== 'Vector') throw new PGError("Vector() takes coordinates or a string like '<1, 2, 3>'", line);
          return parsed;
        }
        const items = all.map((v) => {
          const item = this.toMath(v, line);
          if (item.kind !== 'Real' && item.kind !== 'Formula') throw new PGError('vector coordinates must be numbers or formulas', line);
          return item;
        });
        return this.parse(() => makeVector(items, this.context), line);
      }
      case 'Matrix': {
        const all = values();
        if (all.length === 1 && typeof all[0] === 'string') {
          const parsed = this.toMath(all[0], line);
          if (parsed.kind !== 'Matrix') throw new PGError("Matrix() takes rows or a string like '[[1, 2], [3, 4]]'", line);
          return parsed;
        }
        // Matrix([[1, 2], [3, 4]]) and Matrix([1, 2], [3, 4]) are the same matrix; Matrix([1, 2]) is one row.
        const rows = all.length === 1 && typeof all[0] === 'object' && all[0].kind === 'arrayRef' && all[0].items.every((r) => typeof r === 'object' && r.kind === 'arrayRef') ? all[0].items : all;
        const entries = rows.map((row) => {
          if (typeof row !== 'object' || row.kind !== 'arrayRef') throw new PGError('Matrix() takes rows like [1, 2]', line);
          return row.items.map((v) => {
            const entry = this.toMath(v, line);
            if (entry.kind !== 'Real' && entry.kind !== 'Formula') throw new PGError('matrix entries must be numbers or formulas', line);
            return entry;
          });
        });
        return this.parse(() => makeMatrix(entries, this.context), line);
      }
    }
    if (name in perlMath) {
      const [x] = numbers();
      return perlMath[name](x);
    }
    throw new PGError(`${name}() is not supported`, line);
  }

  private method(target: Scalar, name: string, args: Arg[], line: number): Scalar {
    if (typeof target !== 'object') throw new PGError(`->${name} needs an object`, line);
    const named = () =>
      args.map((a) => {
        if (a.key === undefined) throw new PGError(`->${name} takes name => value pairs`, line);
        return [a.key, this.evaluate(a.value)] as const;
      });
    switch (target.kind) {
      case 'context':
        if (name === 'variables' || name === 'flags') return { kind: name, context: target.context };
        break;
      case 'variables':
        if (name === 'add' || name === 'are') {
          const added = named().map(([variable, type]) => {
            if (type !== 'Real') throw new PGError(`variable ${variable}: only 'Real' variables are supported`, line);
            return variable;
          });
          target.context.variables = name === 'are' ? added : [...new Set([...target.context.variables, ...added])];
          return '';
        }
        break;
      case 'flags':
        if (name === 'set') {
          for (const [flag, value] of named()) {
            const flags = target.context.flags;
            if (flag === 'tolType') {
              if (value !== 'relative' && value !== 'absolute') throw new PGError("tolType is 'relative' or 'absolute'", line);
              flags.tolType = value;
            } else if (flag === 'tolerance' || flag === 'zeroLevel' || flag === 'zeroLevelTol' || flag === 'num_points') {
              flags[flag] = this.number(value, line);
            } else throw new PGError(`the flag ${flag} is not supported`, line);
          }
          return '';
        }
        break;
      case 'Formula':
      case 'Real':
        if (name === 'eval') return this.evalAt(target, named(), line);
        if (name === 'reduce') return reduceValue(target);
        break;
      case 'List':
      case 'Vector':
      case 'Point':
        if (name === 'reduce') return reduceValue(target);
        break;
      case 'Matrix':
        return this.parse(() => this.matrixMethod(target, name, args, line), line);
    }
    throw new PGError(`->${name} is not supported here`, line);
  }

  private matrixMethod(target: Matrix, name: string, args: Arg[], line: number): Scalar {
    switch (name) {
      case 'reduce':
        return reduceValue(target);
      case 'transpose':
        return transpose(target);
      case 'det':
        return { kind: 'Real', value: determinant(target), context: target.context };
      case 'inverse':
        return inverse(target);
      case 'element': {
        // MathObjects numbers rows and columns from 1.
        const [i, j] = this.positional(args, '->element', line).map((v) => this.number(v, line));
        const entry = target.rows[i - 1]?.[j - 1];
        if (entry === undefined) throw new PGError(`->element(${i}, ${j}) is outside the ${target.rows.length} by ${target.rows[0].length} matrix`, line);
        return entry;
      }
    }
    throw new PGError(`->${name} is not supported on a matrix (only reduce, transpose, det, inverse, element)`, line);
  }

  private evalAt(target: Real | FormulaValue, values: (readonly [string, Scalar])[], line: number): Real {
    if (target.kind === 'Real') return target;
    const scope = Object.fromEntries(values.map(([k, v]) => [k, this.number(v, line)]));
    const missing = target.formula.variables.filter((v) => !(v in scope));
    if (missing.length > 0) throw new PGError(`->eval needs a value for ${missing.join(', ')}`, line);
    const value = evaluate(target.formula.node, scope);
    if (!Number.isFinite(value)) throw new PGError(`the formula is not defined at ${JSON.stringify(scope)}`, line);
    return { kind: 'Real', value, context: target.context };
  }
}
