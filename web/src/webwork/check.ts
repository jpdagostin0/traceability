// Answer checking the way MathObjects does it: fuzzy reals, formulas compared
// at random points, order-free lists, intervals and vectors.
import { evaluate, FormulaError } from './math';
import { mulberry32 } from './random';
import { compute, valueTex, type Context, type FormulaValue, type MathValue, type Real } from './values';

/** The verdict on one answer blank. */
export interface Feedback {
  /** 0 to 1; lists earn partial credit. */
  score: number;
  /** Why the answer could not be read, or a hint about its shape. */
  message?: string;
  /** True when the answer did not parse, so it was not graded. */
  parseError?: boolean;
}

/**
 * WeBWorK's fuzzy equality: relative to the correct value, absolute near zero.
 * Values below `zeroLevelTol` are float noise (`cos(pi/2)`) and count as 0.
 */
export function equalNumbers(correctValue: number, studentValue: number, context: Context): boolean {
  if (!Number.isFinite(correctValue) || !Number.isFinite(studentValue)) return correctValue === studentValue;
  const { tolerance, tolType, zeroLevel, zeroLevelTol } = context.flags;
  const [correct, student] = [correctValue, studentValue].map((v) => (Math.abs(v) < zeroLevelTol ? 0 : v));
  if (tolType === 'absolute') return Math.abs(correct - student) <= tolerance;
  if (Math.abs(correct) < zeroLevel || Math.abs(student) < zeroLevel) return Math.abs(correct - student) <= zeroLevelTol;
  return Math.abs(correct - student) <= tolerance * Math.abs(correct);
}

type Scalar = Real | FormulaValue;

const valueAt = (value: Scalar, point: Record<string, number>) =>
  value.kind === 'Real' ? value.value : evaluate(value.formula.node, point);

/**
 * Formula equivalence: both sides agree at `num_points` random points of the
 * variables' range, skipping points where the correct formula is undefined.
 * The points are the same on every check, so a verdict never flickers.
 */
export function equalFormulas(correct: Scalar, student: Scalar, context: Context): boolean {
  if (correct.kind === 'Real' && student.kind === 'Real') return equalNumbers(correct.value, student.value, context);
  const random = mulberry32(0x5eed);
  const [low, high] = context.flags.limits;
  let tested = 0;
  for (let attempt = 0; attempt < context.flags.num_points * 20 && tested < context.flags.num_points; attempt++) {
    const point = Object.fromEntries(context.variables.map((v) => [v, low + (high - low) * random()]));
    const expected = valueAt(correct, point);
    if (!Number.isFinite(expected)) continue;
    if (!equalNumbers(expected, valueAt(student, point), context)) return false;
    tested++;
  }
  return tested > 0;
}

function same(correct: MathValue, student: MathValue): boolean {
  const context = correct.context;
  switch (correct.kind) {
    case 'Real':
    case 'Formula':
      return (student.kind === 'Real' || student.kind === 'Formula') && equalFormulas(correct, student, context);
    case 'Interval':
      return (
        student.kind === 'Interval' &&
        correct.leftOpen === student.leftOpen &&
        correct.rightOpen === student.rightOpen &&
        equalNumbers(correct.left, student.left, context) &&
        equalNumbers(correct.right, student.right, context)
      );
    case 'Vector':
    case 'Point':
      return (
        student.kind === correct.kind &&
        student.items.length === correct.items.length &&
        correct.items.every((item, i) => equalFormulas(item, student.items[i], context))
      );
    case 'Matrix':
      return (
        student.kind === 'Matrix' &&
        student.rows.length === correct.rows.length &&
        correct.rows.every((row, i) => student.rows[i].length === row.length && row.every((entry, j) => equalFormulas(entry, student.rows[i][j], context)))
      );
    case 'List':
      return student.kind === 'List' && listScore(correct.items, student.items) === 1;
  }
}

function listScore(correct: MathValue[], student: MathValue[]): number {
  const unmatched = [...correct];
  let matched = 0;
  for (const item of student) {
    const at = unmatched.findIndex((c) => same(c, item));
    if (at >= 0) {
      unmatched.splice(at, 1);
      matched++;
    }
  }
  return matched / Math.max(correct.length, student.length);
}

const shapes: Record<MathValue['kind'], string> = {
  Real: 'a number',
  Formula: 'a formula',
  List: 'a list',
  Interval: 'an interval',
  Vector: 'a vector',
  Point: 'a point',
  Matrix: 'a matrix',
};

/** `ai + bj + ck` always has 3 coordinates: drop a zero k coordinate to fit a 2-D vector. */
function fitUnits(items: Scalar[], length: number): Scalar[] {
  const zero = (item: Scalar) => (item.kind === 'Real' ? item.value === 0 : item.formula.variables.length === 0 && evaluate(item.formula.node, {}) === 0);
  if (items.length > length && items.slice(length).every(zero)) return items.slice(0, length);
  return items;
}

/** Parses a student's answer for the blank whose answer is `correct`, rejecting the wrong kind of answer. */
export function parseAnswer(correct: MathValue, input: string): MathValue {
  const student = compute(input, correct.context);
  const looks = `it looks like ${shapes[student.kind]}`;
  switch (correct.kind) {
    case 'Real':
      if (student.kind !== 'Real') throw new FormulaError(`Your answer isn't a number (${looks})`);
      break;
    case 'Formula':
      if (student.kind !== 'Real' && student.kind !== 'Formula') throw new FormulaError(`Your answer isn't a formula (${looks})`);
      break;
    case 'List':
      return student.kind === 'List' ? student : { kind: 'List', items: [student], context: correct.context };
    case 'Interval':
    case 'Vector':
    case 'Point':
      if (student.kind !== correct.kind) throw new FormulaError(`Your answer isn't ${shapes[correct.kind]} (${looks})`);
      if ((student.kind === 'Vector' || student.kind === 'Point') && (correct.kind === 'Vector' || correct.kind === 'Point')) {
        const items = student.kind === 'Vector' && student.units ? fitUnits(student.items, correct.items.length) : student.items;
        if (items.length !== correct.items.length) throw new FormulaError(`The ${correct.kind.toLowerCase()} should have ${correct.items.length} coordinates`);
        return { ...student, items };
      }
      break;
    case 'Matrix': {
      if (student.kind !== 'Matrix') throw new FormulaError(`Your answer isn't a matrix (${looks})`);
      const size = (m: typeof student) => `${m.rows.length} by ${m.rows[0].length}`;
      if (size(student) !== size(correct)) throw new FormulaError(`The matrix should be ${size(correct)}, not ${size(student)}`);
    }
  }
  return student;
}

/** TeX of what the student typed, as typed (not evaluated), for the live preview. */
export function previewTex(correct: MathValue, input: string): string {
  const typed = compute(input, correct.context, true);
  if (typed.kind === 'Vector' && typed.units && correct.kind === 'Vector') return valueTex({ ...typed, items: fitUnits(typed.items, correct.items.length) });
  return valueTex(typed);
}

/** Grades `input` against `correct`. */
export function checkAnswer(correct: MathValue, input: string): Feedback {
  let student: MathValue;
  try {
    student = parseAnswer(correct, input);
  } catch (error) {
    if (error instanceof FormulaError) return { score: 0, message: error.message, parseError: true };
    throw error;
  }
  if (correct.kind === 'List' && student.kind === 'List') {
    const score = listScore(correct.items, student.items);
    if (score === 1) return { score };
    const count = student.items.length - correct.items.length;
    const message = count < 0 ? 'There should be more entries in your list' : count > 0 ? 'There should be fewer entries in your list' : undefined;
    return { score, message };
  }
  return { score: same(correct, student) ? 1 : 0 };
}
