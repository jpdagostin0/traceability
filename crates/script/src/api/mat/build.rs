//! Constructors: tables, filled matrices, random matrices, ranges, grids
//! and concatenation.

use mlua::{Lua, Table, Value, Variadic};

use super::matrix::{Arg, M, Matrix, concat, elements, error, is_vector, size, to_mat};
use crate::api::function;
use crate::config::as_number;

/// Most elements one constructor may allocate (128 MB of doubles); Rust
/// allocations do not count towards the Lua memory limit.
pub(super) const MAX_ELEMENTS: usize = 1 << 24;

/// Seed of the generator behind `mat.rand` when a script is loaded.
const DEFAULT_SEED: u64 = 0x5eed;

/// The random number generator of one Lua state.
pub(super) struct Random(fastrand::Rng);

impl Default for Random {
    fn default() -> Self {
        Random(fastrand::Rng::with_seed(DEFAULT_SEED))
    }
}

/// Checks that `rows x cols` is a size a script may allocate.
pub(super) fn check_size(name: &str, rows: usize, cols: usize) -> mlua::Result<()> {
    match rows.checked_mul(cols) {
        Some(n) if n <= MAX_ELEMENTS => Ok(()),
        _ => Err(error(
            name,
            format!("{rows}x{cols} is too large (at most {MAX_ELEMENTS} elements)"),
        )),
    }
}

fn count(name: &str, what: &str, n: f64) -> mlua::Result<usize> {
    if n >= 0.0 && n.fract() == 0.0 && n <= MAX_ELEMENTS as f64 {
        Ok(n as usize)
    } else {
        Err(error(
            name,
            format!("{what} must be a non-negative integer, got {n}"),
        ))
    }
}

/// `(m, n)` from `f(m, n)`, or `n x n` from `f(n)`.
fn dims(name: &str, m: f64, n: Option<f64>) -> mlua::Result<(usize, usize)> {
    let rows = count(name, "the row count", m)?;
    let cols = match n {
        Some(n) => count(name, "the column count", n)?,
        None => rows,
    };
    check_size(name, rows, cols)?;
    Ok((rows, cols))
}

/// @brief Builds a matrix from a table of rows.
///
/// Each entry of `rows` is a row: a table of numbers, or of matrices to
/// place side by side. A plain list of numbers makes a column vector, and
/// matrices in the list are stacked, so `{ A, B }` is MATLAB's `[A; B]` and
/// `{ { A, B } }` is `[A, B]`. Calling the module itself, `mat{...}`, is the
/// same. Given a matrix it returns a copy.
///
/// @lua mat.new(rows)
/// @param rows `table|Matrix|number` Rows, a list, a matrix or a number.
/// @return `Matrix`
/// @code{.lua}
/// local A = mat.new{{1, 2}, {3, 4}}
/// local v = mat{1, 2, 3}    -- 3x1
/// local B = mat{{A, v:sub({1, 2}, 1)}} -- 2x3
/// @endcode
fn new(_: &Lua, rows: Value) -> mlua::Result<Matrix> {
    to_mat(&rows).map(Matrix)
}

/// @brief A matrix of zeros: `m x n`, or `m x m` without `n`.
///
/// @lua mat.zeros(m, n)
/// @param m `integer` Rows.
/// @param n `integer?` Columns, `m` by default.
/// @return `Matrix`
fn zeros(_: &Lua, (m, n): (f64, Option<f64>)) -> mlua::Result<Matrix> {
    let (rows, cols) = dims("mat.zeros", m, n)?;
    Ok(Matrix(M::zeros(rows, cols)))
}

/// @brief A matrix of ones: `m x n`, or `m x m` without `n`.
///
/// @lua mat.ones(m, n)
/// @param m `integer` Rows.
/// @param n `integer?` Columns, `m` by default.
/// @return `Matrix`
fn ones(_: &Lua, (m, n): (f64, Option<f64>)) -> mlua::Result<Matrix> {
    let (rows, cols) = dims("mat.ones", m, n)?;
    Ok(Matrix(M::full(rows, cols, 1.0)))
}

/// @brief An identity matrix: `m x n`, or `m x m` without `n`.
///
/// @lua mat.eye(m, n)
/// @param m `integer` Rows.
/// @param n `integer?` Columns, `m` by default.
/// @return `Matrix`
fn eye(_: &Lua, (m, n): (f64, Option<f64>)) -> mlua::Result<Matrix> {
    let (rows, cols) = dims("mat.eye", m, n)?;
    Ok(Matrix(M::identity(rows, cols)))
}

fn random(
    lua: &Lua,
    name: &str,
    m: Option<f64>,
    n: Option<f64>,
    mut sample: impl FnMut(&mut fastrand::Rng) -> f64,
) -> mlua::Result<Value> {
    let mut random = lua
        .app_data_mut::<Random>()
        .ok_or_else(|| error(name, "no random generator"))?;
    let Some(m) = m else {
        return Ok(Value::Number(sample(&mut random.0)));
    };
    let (rows, cols) = dims(name, m, n)?;
    let a = M::from_fn(rows, cols, |_, _| sample(&mut random.0));
    drop(random);
    Ok(Value::UserData(lua.create_userdata(Matrix(a))?))
}

/// @brief Uniform random numbers in `[0, 1)`.
///
/// Without arguments it returns one number. The generator is seeded the
/// same way every time the script loads, so results are reproducible; but
/// frames may be evaluated in any order, so draw random values in
/// `pipeline.load` (or reseed with `mat.seed` in `pipeline.draw`).
///
/// @lua mat.rand(m, n)
/// @param m `integer?` Rows.
/// @param n `integer?` Columns, `m` by default.
/// @return `Matrix|number`
fn rand(lua: &Lua, (m, n): (Option<f64>, Option<f64>)) -> mlua::Result<Value> {
    random(lua, "mat.rand", m, n, |rng| rng.f64())
}

/// @brief Standard normal random numbers (mean 0, deviation 1).
///
/// Uses the same generator as `mat.rand`.
///
/// @lua mat.randn(m, n)
/// @param m `integer?` Rows.
/// @param n `integer?` Columns, `m` by default.
/// @return `Matrix|number`
fn randn(lua: &Lua, (m, n): (Option<f64>, Option<f64>)) -> mlua::Result<Value> {
    random(lua, "mat.randn", m, n, |rng| {
        // Box-Muller; 1 - u keeps the logarithm finite.
        let (u, v) = (1.0 - rng.f64(), rng.f64());
        (-2.0 * u.ln()).sqrt() * (std::f64::consts::TAU * v).cos()
    })
}

/// @brief Reseeds the generator behind `mat.rand` and `mat.randn`.
///
/// @lua mat.seed(n)
/// @param n `integer` Any integer.
fn seed(lua: &Lua, n: f64) -> mlua::Result<()> {
    let mut random = lua
        .app_data_mut::<Random>()
        .ok_or_else(|| error("mat.seed", "no random generator"))?;
    random.0.seed(n as i64 as u64);
    Ok(())
}

/// @brief A diagonal matrix from a vector, or the diagonal of a matrix.
///
/// `k` selects a diagonal: 0 the main one, positive above, negative below.
///
/// @lua mat.diag(v, k)
/// @lua A:diag(k)
/// @param v `Matrix|number|number[]|number[][]` Vector (builds a matrix) or matrix (extracts).
/// @param k `integer?` Diagonal offset, 0 by default.
/// @return `Matrix`
fn diag(_: &Lua, (v, k): (Arg, Option<f64>)) -> mlua::Result<Matrix> {
    let v = v.0;
    let k = k.unwrap_or(0.0) as i64;
    let (dr, dc) = if k >= 0 {
        (0, k as usize)
    } else {
        ((-k) as usize, 0)
    };
    if is_vector(&v) {
        let values = elements(&v);
        let n = values.len() + k.unsigned_abs() as usize;
        check_size("mat.diag", n, n)?;
        let mut out = M::zeros(n, n);
        for (i, x) in values.iter().enumerate() {
            out[(i + dr, i + dc)] = *x;
        }
        return Ok(Matrix(out));
    }
    let values: Vec<f64> = (0..)
        .map_while(|i| (i + dr < v.nrows() && i + dc < v.ncols()).then(|| v[(i + dr, i + dc)]))
        .collect();
    Ok(Matrix(super::matrix::column(&values)))
}

/// @brief `n` evenly spaced points from `a` to `b`, as a row vector.
///
/// @lua mat.linspace(a, b, n)
/// @param a `number` First value.
/// @param b `number` Last value.
/// @param n `integer?` Number of points, 100 by default.
/// @return `Matrix` `1 x n`.
fn linspace(_: &Lua, (a, b, n): (f64, f64, Option<f64>)) -> mlua::Result<Matrix> {
    let n = count("mat.linspace", "n", n.unwrap_or(100.0))?;
    Ok(Matrix(M::from_fn(1, n, |_, j| {
        if j + 1 == n {
            b
        } else {
            a + (b - a) * j as f64 / (n - 1) as f64
        }
    })))
}

/// @brief The row vector `a, a + step, ...` up to `b` (MATLAB `a:step:b`).
///
/// With two arguments the step is 1 (`a:b`). An empty `1x0` matrix when
/// the step points away from `b`.
///
/// @lua mat.range(a, step, b)
/// @lua mat.colon(a, step, b)
/// @param a `number` First value.
/// @param step `number` Increment, or the end when `b` is omitted.
/// @param b `number?` Bound, never exceeded.
/// @return `Matrix` Row vector.
/// @code{.lua}
/// local r = mat.range(1, 5)         -- 1 2 3 4 5
/// local e = mat.range(0, 0.25, 1)   -- 0 0.25 0.5 0.75 1
/// local A2 = A:sub(mat.range(2, 3), ':')
/// @endcode
fn range(_: &Lua, (a, step, b): (f64, f64, Option<f64>)) -> mlua::Result<Matrix> {
    let (step, b) = match b {
        Some(b) => (step, b),
        None => (1.0, step),
    };
    if !(a.is_finite() && step.is_finite() && b.is_finite()) {
        return Err(error("mat.range", "arguments must be finite numbers"));
    }
    let span = (b - a) / step;
    if step == 0.0 || span < 0.0 {
        return Ok(Matrix(M::zeros(1, 0)));
    }
    // Tolerate rounding so 0:0.1:1 ends at 1.
    let n = (span + span.abs() * 1e-10 + 1e-10).floor() as usize + 1;
    check_size("mat.range", 1, n)?;
    Ok(Matrix(M::from_fn(1, n, |_, j| a + step * j as f64)))
}

/// @brief Tiles a matrix `m` times vertically and `n` times horizontally.
///
/// @lua mat.repmat(A, m, n)
/// @lua A:repmat(m, n)
/// @param A `Matrix|number|number[]|number[][]` Tile.
/// @param m `integer` Vertical copies.
/// @param n `integer?` Horizontal copies, `m` by default.
/// @return `Matrix`
fn repmat(_: &Lua, (a, m, n): (Arg, f64, Option<f64>)) -> mlua::Result<Matrix> {
    let a = a.0;
    let (m, n) = dims("mat.repmat", m, n)?;
    let (rows, cols) = (a.nrows() * m, a.ncols() * n);
    check_size("mat.repmat", rows, cols)?;
    Ok(Matrix(M::from_fn(rows, cols, |i, j| {
        a[(i % a.nrows(), j % a.ncols())]
    })))
}

/// @brief The same elements in column-major order, as `m x n`.
///
/// @lua mat.reshape(A, m, n)
/// @lua A:reshape(m, n)
/// @param A `Matrix|number|number[]|number[][]` Input.
/// @param m `integer` Rows.
/// @param n `integer` Columns.
/// @return `Matrix`
fn reshape(_: &Lua, (a, m, n): (Arg, f64, f64)) -> mlua::Result<Matrix> {
    let a = a.0;
    let (m, n) = dims("mat.reshape", m, Some(n))?;
    if m * n != a.nrows() * a.ncols() {
        return Err(error(
            "mat.reshape",
            format!(
                "cannot reshape {} ({} elements) into {m}x{n}",
                size(&a),
                a.nrows() * a.ncols()
            ),
        ));
    }
    let values = elements(&a);
    Ok(Matrix(M::from_fn(m, n, |i, j| values[j * m + i])))
}

fn concat_args(name: &str, parts: Variadic<Arg>, vertical: bool) -> mlua::Result<Matrix> {
    let parts: Vec<M> = parts.into_iter().map(|p| p.0).collect();
    concat(&parts, vertical)
        .map(Matrix)
        .map_err(|e| error(name, e))
}

/// @brief Places matrices side by side (MATLAB `[A, B]`).
///
/// Row counts must agree; empty matrices are skipped.
///
/// @lua mat.horzcat(...)
/// @lua A:hcat(...)
/// @param ... `Matrix|number|number[]|number[][]` Blocks, left to right.
/// @return `Matrix`
fn horzcat(_: &Lua, parts: Variadic<Arg>) -> mlua::Result<Matrix> {
    concat_args("mat.horzcat", parts, false)
}

/// @brief Stacks matrices (MATLAB `[A; B]`).
///
/// Column counts must agree; empty matrices are skipped.
///
/// @lua mat.vertcat(...)
/// @lua A:vcat(...)
/// @param ... `Matrix|number|number[]|number[][]` Blocks, top to bottom.
/// @return `Matrix`
fn vertcat(_: &Lua, parts: Variadic<Arg>) -> mlua::Result<Matrix> {
    concat_args("mat.vertcat", parts, true)
}

/// @brief Grid coordinates: `X` repeats `x` as rows, `Y` repeats `y` as columns.
///
/// Both are `numel(y) x numel(x)`.
///
/// @lua mat.meshgrid(x, y)
/// @param x `Matrix|number|number[]|number[][]` Grid abscissas.
/// @param y `(Matrix|number|number[]|number[][])?` Grid ordinates, `x` by default.
/// @return `Matrix` `X`.
/// @return `Matrix` `Y`.
/// @code{.lua}
/// local X, Y = mat.meshgrid(mat.linspace(-1, 1, 5))
/// local Z = X:emul(X) + Y:emul(Y)
/// @endcode
fn meshgrid(_: &Lua, (x, y): (Arg, Option<Arg>)) -> mlua::Result<(Matrix, Matrix)> {
    let x = elements(&x.0);
    let y = y.map_or_else(|| x.clone(), |y| elements(&y.0));
    check_size("mat.meshgrid", y.len(), x.len())?;
    Ok((
        Matrix(M::from_fn(y.len(), x.len(), |_, j| x[j])),
        Matrix(M::from_fn(y.len(), x.len(), |i, _| y[i])),
    ))
}

/// @brief A magic square: rows, columns and diagonals have equal sums.
///
/// The same squares as MATLAB's `magic(n)`.
///
/// @lua mat.magic(n)
/// @param n `integer` Order, at least 3 (1 gives `1`; there is none of order 2).
/// @return `Matrix` `n x n`.
fn magic(_: &Lua, n: f64) -> mlua::Result<Matrix> {
    let n = count("mat.magic", "n", n)?;
    check_size("mat.magic", n, n)?;
    Ok(Matrix(magic_square(n)))
}

/// MATLAB's `magic.m`, translated with 0-based indices.
pub(super) fn magic_square(n: usize) -> M {
    if n % 2 == 1 {
        return M::from_fn(n, n, |i, j| {
            let (i, j) = (i + 1, j + 1);
            let a = (i + j + n - (n + 3) / 2) % n;
            let b = (i + 2 * j - 2) % n;
            (n * a + b + 1) as f64
        });
    }
    if n.is_multiple_of(4) {
        return M::from_fn(n, n, |i, j| {
            let k = (i * n + j + 1) as f64;
            if ((i + 1) % 4) / 2 == ((j + 1) % 4) / 2 {
                (n * n) as f64 + 1.0 - k
            } else {
                k
            }
        });
    }
    let p = n / 2;
    let quarter = magic_square(p);
    let block = (p * p) as f64;
    let mut out = M::zeros(n, n);
    for i in 0..p {
        for j in 0..p {
            let v = quarter[(i, j)];
            out[(i, j)] = v;
            out[(i, j + p)] = v + 2.0 * block;
            out[(i + p, j)] = v + 3.0 * block;
            out[(i + p, j + p)] = v + block;
        }
    }
    if n == 2 {
        return out;
    }
    let k = (n - 2) / 4;
    let swap = |out: &mut M, i: usize, j: usize| {
        let t = out[(i, j)];
        out[(i, j)] = out[(i + p, j)];
        out[(i + p, j)] = t;
    };
    for j in (0..k).chain(n - k + 1..n) {
        for i in 0..p {
            swap(&mut out, i, j);
        }
    }
    swap(&mut out, k, 0);
    swap(&mut out, k, k);
    out
}

/// @brief Points as rows: a flat list `{ x1, y1, x2, y2, ... }` with `dim`
/// coordinates per point, or a list of points `{ { x, y }, ... }`.
///
/// `A:points()` turns it back into a flat list, e.g. for `pl:stroke`.
///
/// @lua mat.fromPoints(points, dim)
/// @param points `number[]|number[][]` Coordinates.
/// @param dim `integer?` Coordinates per point for a flat list, 2 by default.
/// @return `Matrix` `n x dim`.
fn from_points(_: &Lua, (points, dim): (Table, Option<f64>)) -> mlua::Result<Matrix> {
    if let Value::Table(_) = points.raw_get::<Value>(1)? {
        return to_mat(&Value::Table(points)).map(Matrix);
    }
    let dim = count("mat.fromPoints", "dim", dim.unwrap_or(2.0))?.max(1);
    let mut values = Vec::with_capacity(points.raw_len());
    for v in points.sequence_values::<Value>() {
        let v = v?;
        values.push(as_number(&v).ok_or_else(|| {
            error(
                "mat.fromPoints",
                format!("points must be numbers, got {}", v.type_name()),
            )
        })?);
    }
    if values.len() % dim != 0 {
        return Err(error(
            "mat.fromPoints",
            format!("{} numbers do not make points of {dim}", values.len()),
        ));
    }
    let n = values.len() / dim;
    Ok(Matrix(M::from_fn(n, dim, |i, j| values[i * dim + j])))
}

/// @brief An independent copy: changes to it do not affect `A`.
///
/// @lua mat.copy(A)
/// @lua A:copy()
/// @param A `Matrix|number|number[]|number[][]` Input.
/// @return `Matrix`
fn copy(_: &Lua, a: Arg) -> mlua::Result<Matrix> {
    Ok(Matrix(a.0))
}

pub(super) fn register(lua: &Lua, t: &Table) -> mlua::Result<()> {
    lua.set_app_data(Random::default());
    t.raw_set("new", function(lua, "mat.new", new)?)?;
    t.raw_set("zeros", function(lua, "mat.zeros", zeros)?)?;
    t.raw_set("ones", function(lua, "mat.ones", ones)?)?;
    t.raw_set("eye", function(lua, "mat.eye", eye)?)?;
    t.raw_set("rand", function(lua, "mat.rand", rand)?)?;
    t.raw_set("randn", function(lua, "mat.randn", randn)?)?;
    t.raw_set("seed", function(lua, "mat.seed", seed)?)?;
    t.raw_set("diag", function(lua, "mat.diag", diag)?)?;
    t.raw_set("linspace", function(lua, "mat.linspace", linspace)?)?;
    t.raw_set("range", function(lua, "mat.range", range)?)?;
    t.raw_set("colon", function(lua, "mat.colon", range)?)?;
    t.raw_set("repmat", function(lua, "mat.repmat", repmat)?)?;
    t.raw_set("reshape", function(lua, "mat.reshape", reshape)?)?;
    t.raw_set("horzcat", function(lua, "mat.horzcat", horzcat)?)?;
    t.raw_set("vertcat", function(lua, "mat.vertcat", vertcat)?)?;
    t.raw_set("hcat", function(lua, "mat.horzcat", horzcat)?)?;
    t.raw_set("vcat", function(lua, "mat.vertcat", vertcat)?)?;
    t.raw_set("meshgrid", function(lua, "mat.meshgrid", meshgrid)?)?;
    t.raw_set("magic", function(lua, "mat.magic", magic)?)?;
    t.raw_set("fromPoints", function(lua, "mat.fromPoints", from_points)?)?;
    t.raw_set("copy", function(lua, "mat.copy", copy)?)?;
    Ok(())
}
