//! Reductions along a dimension, with MATLAB's defaults: matrices reduce
//! their columns (dimension 1), vectors reduce to a number.

use mlua::{Lua, Table, Value};

use super::arith::broadcast;
use super::matrix::{Arg, M, Matrix, error, value};
use crate::api::function;

/// The dimension to work along: `dim` if given, else the first one that is
/// not 1.
pub(super) fn pick_dim(name: &str, a: &M, dim: Option<f64>) -> mlua::Result<usize> {
    match dim {
        None => Ok(if a.nrows() == 1 { 2 } else { 1 }),
        Some(d) if d == 1.0 || d == 2.0 => Ok(d as usize),
        Some(d) => Err(error(name, format!("dim must be 1 or 2, got {d}"))),
    }
}

/// Columns (dimension 1) or rows (dimension 2) as vectors.
pub(super) fn lanes(a: &M, dim: usize) -> Vec<Vec<f64>> {
    if dim == 1 {
        (0..a.ncols()).map(|j| a.col_as_slice(j).to_vec()).collect()
    } else {
        (0..a.nrows())
            .map(|i| (0..a.ncols()).map(|j| a[(i, j)]).collect())
            .collect()
    }
}

/// One value per lane, as a row (dimension 1) or column (dimension 2).
fn gather(dim: usize, values: &[f64]) -> M {
    if dim == 1 {
        M::from_fn(1, values.len(), |_, j| values[j])
    } else {
        M::from_fn(values.len(), 1, |i, _| values[i])
    }
}

/// Lanes rebuilt into a matrix of `a`'s size.
pub(super) fn ungather(a: &M, dim: usize, lanes: &[Vec<f64>]) -> M {
    M::from_fn(a.nrows(), a.ncols(), |i, j| {
        if dim == 1 { lanes[j][i] } else { lanes[i][j] }
    })
}

fn reduce(
    lua: &Lua,
    name: &str,
    a: &M,
    dim: Option<f64>,
    f: impl Fn(&[f64]) -> f64,
) -> mlua::Result<Value> {
    if dim.is_none() && a.nrows() == 0 && a.ncols() == 0 {
        return Ok(Value::Number(f(&[])));
    }
    let dim = pick_dim(name, a, dim)?;
    let values: Vec<f64> = lanes(a, dim).iter().map(|l| f(l)).collect();
    value(lua, gather(dim, &values))
}

fn mean_of(v: &[f64]) -> f64 {
    v.iter().sum::<f64>() / v.len() as f64
}

fn median_of(v: &[f64]) -> f64 {
    if v.is_empty() {
        return f64::NAN;
    }
    let mut v = v.to_vec();
    v.sort_by(f64::total_cmp);
    let n = v.len();
    if n % 2 == 1 {
        v[n / 2]
    } else {
        (v[n / 2 - 1] + v[n / 2]) / 2.0
    }
}

fn var_of(v: &[f64], w: f64) -> f64 {
    let n = v.len() as f64;
    if v.len() == 1 {
        return 0.0;
    }
    let m = mean_of(v);
    let ss: f64 = v.iter().map(|x| (x - m) * (x - m)).sum();
    ss / if w == 1.0 { n } else { n - 1.0 }
}

/// @brief Sum of elements.
///
/// A vector sums to a number; a matrix sums its columns into a row, or
/// its rows into a column with `dim = 2`.
///
/// @lua mat.sum(A, dim)
/// @lua A:sum(dim)
/// @param A `Matrix|number|number[]|number[][]` Input.
/// @param dim `integer?` 1 (down the columns) or 2 (along the rows).
/// @return `Matrix|number`
/// @code{.lua}
/// local A = mat{{1, 2}, {3, 4}}
/// print(A:sum(), A:sum(2), A:sum():sum()) -- [4 6], [3; 7], 10
/// @endcode
fn sum(lua: &Lua, (a, dim): (Arg, Option<f64>)) -> mlua::Result<Value> {
    reduce(lua, "mat.sum", &a.0, dim, |v| v.iter().sum())
}

/// @brief Product of elements, along `dim` like `mat.sum`.
///
/// @lua mat.prod(A, dim)
/// @lua A:prod(dim)
/// @param A `Matrix|number|number[]|number[][]` Input.
/// @param dim `integer?` 1 or 2.
/// @return `Matrix|number`
fn prod(lua: &Lua, (a, dim): (Arg, Option<f64>)) -> mlua::Result<Value> {
    reduce(lua, "mat.prod", &a.0, dim, |v| v.iter().product())
}

/// @brief Mean, along `dim` like `mat.sum`.
///
/// @lua mat.mean(A, dim)
/// @lua A:mean(dim)
/// @param A `Matrix|number|number[]|number[][]` Input.
/// @param dim `integer?` 1 or 2.
/// @return `Matrix|number`
fn mean(lua: &Lua, (a, dim): (Arg, Option<f64>)) -> mlua::Result<Value> {
    reduce(lua, "mat.mean", &a.0, dim, mean_of)
}

/// @brief Median, along `dim` like `mat.sum`.
///
/// @lua mat.median(A, dim)
/// @lua A:median(dim)
/// @param A `Matrix|number|number[]|number[][]` Input.
/// @param dim `integer?` 1 or 2.
/// @return `Matrix|number`
fn median(lua: &Lua, (a, dim): (Arg, Option<f64>)) -> mlua::Result<Value> {
    reduce(lua, "mat.median", &a.0, dim, median_of)
}

fn weight(name: &str, w: Option<f64>) -> mlua::Result<f64> {
    match w.unwrap_or(0.0) {
        w if w == 0.0 || w == 1.0 => Ok(w),
        w => Err(error(name, format!("w must be 0 or 1, got {w}"))),
    }
}

/// @brief Variance, along `dim` like `mat.sum`.
///
/// `w = 0` (default) normalises by `n - 1`, `w = 1` by `n`.
///
/// @lua mat.var(A, w, dim)
/// @lua A:var(w, dim)
/// @param A `Matrix|number|number[]|number[][]` Input.
/// @param w `integer?` Normalisation, 0 or 1.
/// @param dim `integer?` 1 or 2.
/// @return `Matrix|number`
fn var(lua: &Lua, (a, w, dim): (Arg, Option<f64>, Option<f64>)) -> mlua::Result<Value> {
    let w = weight("mat.var", w)?;
    reduce(lua, "mat.var", &a.0, dim, |v| var_of(v, w))
}

/// @brief Standard deviation, the square root of `mat.var`.
///
/// @lua mat.std(A, w, dim)
/// @lua A:std(w, dim)
/// @param A `Matrix|number|number[]|number[][]` Input.
/// @param w `integer?` Normalisation: 0 for `n - 1` (default), 1 for `n`.
/// @param dim `integer?` 1 or 2.
/// @return `Matrix|number`
fn std(lua: &Lua, (a, w, dim): (Arg, Option<f64>, Option<f64>)) -> mlua::Result<Value> {
    let w = weight("mat.std", w)?;
    reduce(lua, "mat.std", &a.0, dim, |v| var_of(v, w).sqrt())
}

fn extreme(
    lua: &Lua,
    name: &str,
    (a, b, dim): (Arg, Option<Arg>, Option<f64>),
    better: fn(f64, f64) -> bool,
) -> mlua::Result<(Value, Value)> {
    if let Some(b) = b {
        let m = broadcast(name, &a.0, &b.0, |x, y| {
            if x.is_nan() || better(y, x) { y } else { x }
        })?;
        return Ok((Value::UserData(lua.create_userdata(Matrix(m))?), Value::Nil));
    }
    let a = a.0;
    if a.nrows() == 0 && a.ncols() == 0 {
        return Ok((Value::Nil, Value::Nil));
    }
    let dim = pick_dim(name, &a, dim)?;
    let (values, indices): (Vec<f64>, Vec<f64>) = lanes(&a, dim)
        .iter()
        .map(|lane| {
            let mut best = (f64::NAN, 0);
            for (k, &x) in lane.iter().enumerate() {
                if !x.is_nan() && (best.0.is_nan() || better(x, best.0)) {
                    best = (x, k);
                }
            }
            (best.0, (best.1 + 1) as f64)
        })
        .unzip();
    Ok((
        value(lua, gather(dim, &values))?,
        value(lua, gather(dim, &indices))?,
    ))
}

/// @brief Largest elements and their indices, or the element-wise maximum.
///
/// `mat.max(A)` reduces along `dim` like `mat.sum` and also returns the
/// (first) index of each maximum; NaN is ignored. `mat.max(A, B)` is the
/// element-wise maximum, broadcasting scalars. Use `mat.max(A, nil, 2)` for
/// the row maxima.
///
/// @lua mat.max(A, B, dim)
/// @lua A:max(B, dim)
/// @param A `Matrix|number|number[]|number[][]` Input.
/// @param B `(Matrix|number|number[]|number[][])?` Second operand for the element-wise form.
/// @param dim `integer?` 1 or 2.
/// @return `Matrix|number` Maxima.
/// @return `Matrix|integer` Their indices (reduction only).
/// @code{.lua}
/// local m, i = mat{3, 9, 4}:max() -- 9, 2
/// local relu = mat.max(A, 0)
/// @endcode
fn max(lua: &Lua, args: (Arg, Option<Arg>, Option<f64>)) -> mlua::Result<(Value, Value)> {
    extreme(lua, "mat.max", args, |x, y| x > y)
}

/// @brief Smallest elements and their indices, or the element-wise minimum.
///
/// Like `mat.max`.
///
/// @lua mat.min(A, B, dim)
/// @lua A:min(B, dim)
/// @param A `Matrix|number|number[]|number[][]` Input.
/// @param B `(Matrix|number|number[]|number[][])?` Second operand for the element-wise form.
/// @param dim `integer?` 1 or 2.
/// @return `Matrix|number` Minima.
/// @return `Matrix|integer` Their indices (reduction only).
fn min(lua: &Lua, args: (Arg, Option<Arg>, Option<f64>)) -> mlua::Result<(Value, Value)> {
    extreme(lua, "mat.min", args, |x, y| x < y)
}

fn accumulate(
    name: &str,
    a: &M,
    dim: Option<f64>,
    f: impl Fn(f64, f64) -> f64,
) -> mlua::Result<Matrix> {
    let dim = pick_dim(name, a, dim)?;
    let mut lanes = lanes(a, dim);
    for lane in &mut lanes {
        for k in 1..lane.len() {
            lane[k] = f(lane[k - 1], lane[k]);
        }
    }
    Ok(Matrix(ungather(a, dim, &lanes)))
}

/// @brief Cumulative sum along `dim` (default: the first that is not 1).
///
/// @lua mat.cumsum(A, dim)
/// @lua A:cumsum(dim)
/// @param A `Matrix|number|number[]|number[][]` Input.
/// @param dim `integer?` 1 or 2.
/// @return `Matrix` Same size as `A`.
fn cumsum(_: &Lua, (a, dim): (Arg, Option<f64>)) -> mlua::Result<Matrix> {
    accumulate("mat.cumsum", &a.0, dim, |x, y| x + y)
}

/// @brief Cumulative product along `dim`, like `mat.cumsum`.
///
/// @lua mat.cumprod(A, dim)
/// @lua A:cumprod(dim)
/// @param A `Matrix|number|number[]|number[][]` Input.
/// @param dim `integer?` 1 or 2.
/// @return `Matrix` Same size as `A`.
fn cumprod(_: &Lua, (a, dim): (Arg, Option<f64>)) -> mlua::Result<Matrix> {
    accumulate("mat.cumprod", &a.0, dim, |x, y| x * y)
}

fn test(
    lua: &Lua,
    name: &str,
    a: &M,
    dim: Option<f64>,
    f: impl Fn(&[f64]) -> bool,
) -> mlua::Result<Value> {
    match reduce(lua, name, a, dim, |v| if f(v) { 1.0 } else { 0.0 })? {
        Value::Number(n) => Ok(Value::Boolean(n != 0.0)),
        other => Ok(other),
    }
}

/// @brief Whether any element is nonzero, along `dim` like `mat.sum`.
///
/// A vector gives a boolean; a matrix gives a row (or column) of 0 and 1.
///
/// @lua mat.any(A, dim)
/// @lua A:any(dim)
/// @param A `Matrix|number|number[]|number[][]` Input.
/// @param dim `integer?` 1 or 2.
/// @return `boolean|Matrix`
fn any(lua: &Lua, (a, dim): (Arg, Option<f64>)) -> mlua::Result<Value> {
    test(lua, "mat.any", &a.0, dim, |v| {
        v.iter().any(|&x| x != 0.0 && !x.is_nan())
    })
}

/// @brief Whether all elements are nonzero, along `dim` like `mat.any`.
///
/// @lua mat.all(A, dim)
/// @lua A:all(dim)
/// @param A `Matrix|number|number[]|number[][]` Input.
/// @param dim `integer?` 1 or 2.
/// @return `boolean|Matrix`
fn all(lua: &Lua, (a, dim): (Arg, Option<f64>)) -> mlua::Result<Value> {
    test(lua, "mat.all", &a.0, dim, |v| v.iter().all(|&x| x != 0.0))
}

pub(super) fn register(lua: &Lua, t: &Table) -> mlua::Result<()> {
    t.raw_set("sum", function(lua, "mat.sum", sum)?)?;
    t.raw_set("prod", function(lua, "mat.prod", prod)?)?;
    t.raw_set("mean", function(lua, "mat.mean", mean)?)?;
    t.raw_set("median", function(lua, "mat.median", median)?)?;
    t.raw_set("var", function(lua, "mat.var", var)?)?;
    t.raw_set("std", function(lua, "mat.std", std)?)?;
    t.raw_set("max", function(lua, "mat.max", max)?)?;
    t.raw_set("min", function(lua, "mat.min", min)?)?;
    t.raw_set("cumsum", function(lua, "mat.cumsum", cumsum)?)?;
    t.raw_set("cumprod", function(lua, "mat.cumprod", cumprod)?)?;
    t.raw_set("any", function(lua, "mat.any", any)?)?;
    t.raw_set("all", function(lua, "mat.all", all)?)?;
    Ok(())
}
