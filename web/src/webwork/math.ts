// Formulas in WeBWorK's calculator syntax, parsed by math.js (the number-only
// build: no units, matrices or complex numbers to leak into answers) and
// evaluated here, so only what WeBWorK's Numeric context knows is accepted.
import { create, parseDependencies } from 'mathjs/number';
import type { MathNode } from 'mathjs';

const math = create({ parseDependencies }, {});

/** A formula the student or the author wrote that WeBWorK would also reject. */
export class FormulaError extends Error {}

const sec = (x: number) => 1 / Math.cos(x);
const csc = (x: number) => 1 / Math.sin(x);
const cot = (x: number) => Math.cos(x) / Math.sin(x);

/** The one-argument functions of WeBWorK's Numeric context; `log` is the natural log there. */
export const functions: Record<string, (x: number) => number> = {
  sin: Math.sin,
  cos: Math.cos,
  tan: Math.tan,
  sec,
  csc,
  cot,
  asin: Math.asin,
  acos: Math.acos,
  atan: Math.atan,
  arcsin: Math.asin,
  arccos: Math.acos,
  arctan: Math.atan,
  sinh: Math.sinh,
  cosh: Math.cosh,
  tanh: Math.tanh,
  exp: Math.exp,
  ln: Math.log,
  log: Math.log,
  log10: Math.log10,
  sqrt: Math.sqrt,
  abs: Math.abs,
};

/** Named constants; `inf` only means something as an interval endpoint. */
export const constants: Record<string, number> = { e: Math.E, pi: Math.PI };

/** A parsed formula and the context variables it uses. */
export interface Formula {
  node: MathNode;
  variables: string[];
}

const operators = new Set(['add', 'subtract', 'multiply', 'divide', 'pow', 'unaryMinus', 'unaryPlus']);

/** Why `node` is outside the Numeric context, or null; collects the variables it uses. */
function check(node: MathNode, variables: readonly string[], used: Set<string>): string | null {
  switch (node.type) {
    case 'ConstantNode':
      return typeof (node as MathNode & { value: unknown }).value === 'number' ? null : 'Only numbers are allowed';
    case 'SymbolNode': {
      const name = (node as MathNode & { name: string }).name;
      if (variables.includes(name)) used.add(name);
      else if (name in functions) return `'${name}' is a function and needs an argument in parentheses, like ${name}(x)`;
      else if (!(name in constants)) return `Variable '${name}' is not defined in this context`;
      return null;
    }
    case 'ParenthesisNode':
      return check((node as MathNode & { content: MathNode }).content, variables, used);
    case 'OperatorNode': {
      const op = node as MathNode & { fn: string; op: string; args: MathNode[] };
      if (!operators.has(op.fn)) return `'${op.op}' is not allowed in formulas`;
      for (const arg of op.args) {
        const problem = check(arg, variables, used);
        if (problem) return problem;
      }
      return null;
    }
    case 'FunctionNode': {
      const call = node as MathNode & { fn: MathNode & { name?: string }; args: MathNode[] };
      const name = call.fn.name ?? '';
      if (!(name in functions)) return `Function '${name}' is not defined in this context`;
      if (call.args.length !== 1) return `Function '${name}' takes one argument`;
      return check(call.args[0], variables, used);
    }
    case 'ArrayNode':
      return 'Brackets [ ] are not allowed here; use parentheses';
    case 'AssignmentNode':
    case 'FunctionAssignmentNode':
      return "'=' is not allowed in this answer";
    default:
      return 'This expression is not allowed in formulas';
  }
}

/** WeBWorK accepts Perl's `**` for powers as well as `^`. */
function normalise(text: string): string {
  return text.replace(/\*\*/g, '^');
}

/** Parses `text` in the given variables, with WeBWorK-style error messages. */
export function parseFormula(text: string, variables: readonly string[]): Formula {
  const source = normalise(text).trim();
  if (!source) throw new FormulaError('The answer is empty');
  let node: MathNode;
  try {
    node = math.parse(source);
  } catch (error) {
    throw new FormulaError(syntaxMessage(error));
  }
  const used = new Set<string>();
  const problem = check(node, variables, used);
  if (problem) throw new FormulaError(problem);
  return { node, variables: variables.filter((v) => used.has(v)) };
}

function syntaxMessage(error: unknown): string {
  const message = error instanceof Error ? error.message : String(error);
  const at = /\(char (\d+)\)/.exec(message);
  const where = at ? ` at character ${at[1]}` : '';
  if (/Parenthesis \) expected|Unexpected end/i.test(message)) return `Missing operand or closing parenthesis${where}`;
  if (/Unexpected operator|Value expected/i.test(message)) return `Missing operand${where}`;
  if (/Syntax error/i.test(message)) return `Unexpected character${where}`;
  return message.replace(/\s*\(char \d+\)/, where);
}

/** The value of `node` with `scope` for the variables; NaN where it is undefined. */
export function evaluate(node: MathNode, scope: Record<string, number>): number {
  const n = node as MathNode & Record<string, unknown>;
  switch (node.type) {
    case 'ConstantNode':
      return n.value as number;
    case 'SymbolNode': {
      const name = n.name as string;
      return name in scope ? scope[name] : (constants[name] ?? NaN);
    }
    case 'ParenthesisNode':
      return evaluate(n.content as MathNode, scope);
    case 'FunctionNode':
      return functions[(n.fn as { name: string }).name](evaluate((n.args as MathNode[])[0], scope));
    case 'OperatorNode': {
      const [a, b] = (n.args as MathNode[]).map((arg) => evaluate(arg, scope));
      switch (n.fn) {
        case 'add':
          return a + b;
        case 'subtract':
          return a - b;
        case 'multiply':
          return a * b;
        case 'divide':
          return a / b;
        case 'pow':
          return a ** b;
        case 'unaryMinus':
          return -a;
        case 'unaryPlus':
          return a;
      }
  }
  }
  return NaN;
}

const greek = new Set(
  'alpha beta gamma delta epsilon zeta eta theta iota kappa lambda mu nu xi rho sigma tau upsilon phi chi psi omega'.split(' '),
);

/** Variables as TeX: Greek names as letters, other names upright when longer than a letter. */
function symbolTex(node: MathNode): string | undefined {
  if (node.type !== 'SymbolNode') return undefined;
  const name = (node as MathNode & { name: string }).name;
  if (name === 'epsilon') return '\\varepsilon';
  if (name === 'pi' || greek.has(name)) return `\\${name}`;
  return name.length > 1 && !(name in functions) ? `\\mathrm{${name}}` : name;
}

const namedFunctions = /\\mathrm\{(ln|arcsin|arccos|arctan|sec|csc|cot|sinh|cosh|tanh|exp)\}/g;

/** The formula as TeX, the way WeBWorK typesets it (juxtaposition for implicit products). */
export function formulaTex(node: MathNode): string {
  return node
    .toTex({ parenthesis: 'auto', implicit: 'hide', handler: symbolTex })
    .replace(namedFunctions, '\\$1')
    .replace(/\\mathrm\{log10\}/g, '\\log_{10}')
    .replace(/(\d)\s*~\s*(?=\d)/g, '$1\\cdot ')
    .replace(/~/g, ' ')
    .replace(/\s+/g, ' ')
    .trim();
}

/** The formula in calculator syntax, as WeBWorK shows a correct answer. */
export function formulaText(node: MathNode): string {
  return node.toString({ parenthesis: 'auto', implicit: 'hide' }).replace(/ \^ /g, '^');
}
