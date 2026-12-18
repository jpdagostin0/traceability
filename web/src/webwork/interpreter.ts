// Runs the statements of a problem: PG's randomisation, the MathObjects
// constructors and the context methods of the supported subset.
import { evaluate, FormulaError } from './math';
import { parseExpression, PGError, type Arg, type Expr, type Statement } from './perl';
import { pgListRandom, pgNonZeroRandom, pgRandom } from './random';
import {
  compute,
  contextNames,
  createContext,
  makeInterval,
  makeScalar,
  makeVector,
  reduceValue,
  valueTex,
  valueText,
  type Context,
  type ContextName,
  type FormulaValue,
  type MathValue,
  type Real,
} from './values';

/** Handles for `Context()`, `Context()->variables` and `Context()->flags`. */
type Handle = { kind: 'context' | 'variables' | 'flags'; context: Context } | { kind: 'beginproblem' };

/** A Perl scalar of the subset. */
export type Scalar = number | string | MathValue | Handle;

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

const isMath = (value: Scalar): value is MathValue =>
  typeof value === 'object' && ['Real', 'Formula', 'List', 'Interval', 'Vector', 'Point'].includes(value.kind);

/** Perl's number formatting (15 significant digits). */
export function perlNumber(value: number): string {
  return String(Number(value.toPrecision(15)));
}

/** The interpreter state of one run of a problem. */
export class Interpreter {
  readonly variables = new Map<string, Scalar>();
  context: Context = createContext('Numeric');
  documentStarted = false;
  documentEnded = false;

  constructor(private readonly random: () => number) {}

  run(statements: Statement[]) {
    for (const statement of statements) {
      if (this.documentEnded) throw new PGError('code after ENDDOCUMENT()', statement.line);
      if (!this.documentStarted && !(statement.value.type === 'call' && statement.value.name === 'DOCUMENT')) {
        throw new PGError('the problem must start with DOCUMENT();', statement.line);
      }
      const value = this.evaluate(statement.value);
      if (statement.type === 'assign') this.variables.set(statement.name, value);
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

  private interpolate(text: string, line: number): string {
    const escapes: Record<string, string> = { n: '\n', t: '\t' };
    return text.replace(/\\(.)|\$\{(\w+)\}|\$(\w+)(\[|\{)?/g, (_, escaped: string, braced: string, name: string, index: string) => {
      if (escaped !== undefined) return escapes[escaped] ?? escaped;
      if (index) throw new PGError(`"$${name}${index}" reads an array or hash element, which is not supported; write \${${name}}${index}`, line);
      return this.text(this.variable(braced ?? name, line), line);
    });
  }

  evaluate(expr: Expr): Scalar {
    switch (expr.type) {
      case 'number':
        return expr.value;
      case 'string':
        return expr.interpolate ? this.interpolate(expr.value, expr.line) : expr.value.replace(/\\([\\'])/g, '$1');
      case 'variable':
        return this.variable(expr.name, expr.line);
      case 'negate':
        return this.arithmetic('-', 0, this.evaluate(expr.operand), expr.line);
      case 'binary': {
        const left = this.evaluate(expr.left);
        const right = this.evaluate(expr.right);
        if (expr.op === '.') return this.text(left, expr.line) + this.text(right, expr.line);
        return this.arithmetic(expr.op, left, right, expr.line);
      }
      case 'call':
        return this.call(expr.name, expr.args, expr.line);
      case 'method':
        return this.method(this.evaluate(expr.target), expr.name, expr.args, expr.line);
    }
  }

  /** Numbers combine as numbers; a MathObject operand makes the result a MathObject, as MathObjects overloads do. */
  private arithmetic(op: string, left: Scalar, right: Scalar, line: number): Scalar {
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

  private positional(args: Arg[], name: string, line: number): Scalar[] {
    if (args.some((a) => a.key !== undefined)) throw new PGError(`${name}() takes no named arguments`, line);
    return args.map((a) => this.evaluate(a.value));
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
        return pgListRandom(this.random, values());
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
    }
    throw new PGError(`->${name} is not supported here`, line);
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
