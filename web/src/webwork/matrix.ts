// Matrix arithmetic for the Perl side of the Matrix context: what problems
// need to build answers (sums, products, transpose, determinant, inverse).
import { FormulaError } from './math';
import { makeMatrix, type Context, type FormulaValue, type Matrix, type Real } from './values';

type Entry = Real | FormulaValue;

/** The entries as numbers; formulas have no number to compute with. */
function numbers(matrix: Matrix): number[][] {
  return matrix.rows.map((row) =>
    row.map((entry) => {
      if (entry.kind !== 'Real') throw new FormulaError('matrix arithmetic needs numeric entries');
      return entry.value;
    }),
  );
}

function fromNumbers(values: number[][], context: Context): Matrix {
  return makeMatrix(values.map((row) => row.map((value): Entry => ({ kind: 'Real', value, context }))), context);
}

const size = (m: number[][]) => `${m.length} by ${m[0].length}`;

/** `a + b`, `a - b`: entry by entry, same sizes. */
export function addMatrices(a: Matrix, b: Matrix, sign: 1 | -1): Matrix {
  const [x, y] = [numbers(a), numbers(b)];
  if (size(x) !== size(y)) throw new FormulaError(`cannot add a ${size(x)} and a ${size(y)} matrix`);
  return fromNumbers(x.map((row, i) => row.map((v, j) => v + sign * y[i][j])), a.context);
}

/** `a * b`: the matrix product. */
export function multiplyMatrices(a: Matrix, b: Matrix): Matrix {
  const [x, y] = [numbers(a), numbers(b)];
  if (x[0].length !== y.length) throw new FormulaError(`cannot multiply a ${size(x)} by a ${size(y)} matrix`);
  return fromNumbers(x.map((row) => y[0].map((_, j) => row.reduce((sum, v, k) => sum + v * y[k][j], 0))), a.context);
}

/** `k * a`. */
export function scaleMatrix(a: Matrix, k: number): Matrix {
  return fromNumbers(numbers(a).map((row) => row.map((v) => k * v)), a.context);
}

export function transpose(a: Matrix): Matrix {
  return makeMatrix(a.rows[0].map((_, j) => a.rows.map((row) => row[j])), a.context);
}

function square(a: Matrix): number[][] {
  const x = numbers(a);
  if (x.length !== x[0].length) throw new FormulaError(`a ${size(x)} matrix is not square`);
  return x;
}

/** The determinant, by Gaussian elimination with partial pivoting. */
export function determinant(a: Matrix): number {
  const x = square(a).map((row) => [...row]);
  let det = 1;
  for (let col = 0; col < x.length; col++) {
    const pivot = x.reduce((best, row, i) => (i >= col && Math.abs(row[col]) > Math.abs(x[best][col]) ? i : best), col);
    if (x[pivot][col] === 0) return 0;
    if (pivot !== col) {
      [x[pivot], x[col]] = [x[col], x[pivot]];
      det = -det;
    }
    det *= x[col][col];
    for (let i = col + 1; i < x.length; i++) {
      const factor = x[i][col] / x[col][col];
      for (let j = col; j < x.length; j++) x[i][j] -= factor * x[col][j];
    }
  }
  return det;
}

/** The inverse, by Gauss-Jordan elimination; an error for a singular matrix. */
export function inverse(a: Matrix): Matrix {
  const x = square(a);
  const n = x.length;
  const m = x.map((row, i) => [...row, ...row.map((_, j) => (i === j ? 1 : 0))]);
  for (let col = 0; col < n; col++) {
    const pivot = m.reduce((best, row, i) => (i >= col && Math.abs(row[col]) > Math.abs(m[best][col]) ? i : best), col);
    if (Math.abs(m[pivot][col]) < 1e-12) throw new FormulaError('the matrix is singular, so it has no inverse');
    [m[pivot], m[col]] = [m[col], m[pivot]];
    const p = m[col][col];
    m[col] = m[col].map((v) => v / p);
    for (let i = 0; i < n; i++) {
      if (i === col) continue;
      const factor = m[i][col];
      m[i] = m[i].map((v, j) => v - factor * m[col][j]);
    }
  }
  return fromNumbers(m.map((row) => row.slice(n)), a.context);
}
