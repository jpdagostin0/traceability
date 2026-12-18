// MathObjects' `->reduce`: the common reduction rules, so a randomised
// formula like `0 y + 1 z` or `x + -3` shows as `z` or `x - 3`.
import type { MathNode } from 'mathjs';
import { math } from './math';

type Operator = MathNode & { fn: string; args: MathNode[] };

/** The binary operators formulas may contain. */
const symbols = { add: '+', subtract: '-', multiply: '*', divide: '/', pow: '^' } as const;
type Binary = keyof typeof symbols;

const unwrap = (node: MathNode): MathNode => (node.type === 'ParenthesisNode' ? unwrap((node as MathNode & { content: MathNode }).content) : node);

const operator = (node: MathNode, fn?: string): Operator | undefined => {
  const inner = unwrap(node);
  return inner.type === 'OperatorNode' && (fn === undefined || (inner as Operator).fn === fn) ? (inner as Operator) : undefined;
};

const isNumber = (node: MathNode, value: number): boolean => {
  const inner = unwrap(node);
  if (inner.type === 'ConstantNode') return (inner as MathNode & { value: unknown }).value === value;
  const negated = operator(inner, 'unaryMinus');
  return negated !== undefined && value !== 0 && isNumber(negated.args[0], -value);
};

/** The operand of a negation `-a`, if `node` is one. */
const negated = (node: MathNode) => operator(node, 'unaryMinus')?.args[0];

const constant = (value: number) => new math.ConstantNode(value);
const negate = (node: MathNode) => new math.OperatorNode('-', 'unaryMinus', [node]);
const binary = (fn: Binary, a: MathNode, b: MathNode, implicit = false) => new math.OperatorNode(symbols[fn], fn, [a, b], implicit);

/**
 * Applies WeBWorK's default reduction rules bottom-up: `0*x`, `1*x`, `x^1`,
 * `x^0`, `x+0`, `0-x`, `x/1`, `0/x`, `x + -y` to `x - y`, `x - -y` to
 * `x + y`, `-1*x` to `-x`, `(-a)*b` and `a*(-b)` to `-(a*b)`, `--x` to `x`.
 */
export function reduce(node: MathNode): MathNode {
  if (node.type === 'ParenthesisNode') {
    const inner = reduce((node as MathNode & { content: MathNode }).content);
    return inner.type === 'OperatorNode' ? new math.ParenthesisNode(inner) : inner;
  }
  if (node.type !== 'OperatorNode') return node.map(reduce);
  const { fn, args, implicit } = node as Operator & { implicit: boolean };
  const [a, b] = args.map(reduce);
  switch (fn) {
    case 'unaryPlus':
      return a;
    case 'unaryMinus':
      if (isNumber(a, 0)) return constant(0);
      return negated(a) ?? negate(a);
    case 'add':
      if (isNumber(a, 0)) return b;
      if (isNumber(b, 0)) return a;
      if (negated(b)) return binary('subtract', a, negated(b)!);
      return binary(fn, a, b);
    case 'subtract':
      if (isNumber(b, 0)) return a;
      if (isNumber(a, 0)) return reduce(negate(b));
      if (negated(b)) return binary('add', a, negated(b)!);
      return binary(fn, a, b);
    case 'multiply':
      if (isNumber(a, 0) || isNumber(b, 0)) return constant(0);
      if (isNumber(a, 1)) return b;
      if (isNumber(b, 1)) return a;
      if (isNumber(a, -1)) return reduce(negate(b));
      if (isNumber(b, -1)) return reduce(negate(a));
      if (negated(a)) return negate(reduce(binary(fn, negated(a)!, b, implicit)));
      if (negated(b)) return negate(reduce(binary(fn, a, negated(b)!, implicit)));
      return binary(fn, a, b, implicit);
    case 'divide':
      if (isNumber(a, 0) && !isNumber(b, 0)) return constant(0);
      if (isNumber(b, 1)) return a;
      return binary(fn, a, b);
    case 'pow':
      if (isNumber(b, 1)) return a;
      if (isNumber(b, 0) || isNumber(a, 1)) return constant(1);
      return binary(fn, a, b);
  }
  return node;
}
