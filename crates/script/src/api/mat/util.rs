//! Searching, sorting, reordering, calculus on samples, interpolation and
//! polynomials.

use faer::linalg::solvers::SolveLstsq;
use mlua::{Lua, Table, Value};

use super::matrix::{
    Arg, M, Matrix, column, elements, error, is_vector, shaped_like, size, to_mat,
};
use super::reduce::{lanes, pick_dim, ungather};
use crate::api::function;
use crate::config::as_number;

/// @brief Linear indices of the nonzero elements.
///
/// A row vector gives a row, anything else a column. `k` keeps the first
/// `k`.
///
/// @lua mat.find(A, k)
/// @lua A:find(k)
/// @param A `Matrix|number|number[]|number[][]` Input; NaN counts as nonzero.
/// @param k `integer?` Most indices to return.
/// @return `Matrix`
fn find(_: &Lua, (a, k): (Arg, Option<f64>)) -> mlua::Result<Matrix> {
    let a = a.0;
    let limit = k.map_or(usize::MAX, |k| k.max(0.0) as usize);
    let found: Vec<f64> = elements(&a)
        .iter()
        .enumerate()
        .filter(|(_, x)| **x != 0.0)
        .take(limit)
        .map(|(i, _)| (i + 1) as f64)
        .collect();
    Ok(Matrix(shaped_like(&a, &found)))
}

fn descending(mode: &Option<String>) -> mlua::Result<bool> {
    match mode.as_deref() {
        None | Some("ascend") => Ok(false),
        Some("descend") => Ok(true),
        Some(other) => Err(error(
            "mat.sort",
            format!("mode must be 'ascend' or 'descend', got '{other}'"),
        )),
    }
}

/// @brief Sorts along `dim` (default: the first that is not 1).
///
/// The sort is stable and puts NaN last.
///
/// @lua mat.sort(A, dim, mode)
/// @lua A:sort(dim, mode)
/// @param A `Matrix|number|number[]|number[][]` Input.
/// @param dim `integer?` 1 or 2.
/// @param mode `string?` `'ascend'` (default) or `'descend'`.
/// @return `Matrix` Sorted values.
/// @return `Matrix` Their original indices along `dim`.
/// @code{.lua}
/// local s, i = mat{3, 1, 2}:sort() -- s = { 1; 2; 3 }, i = { 2; 3; 1 }
/// @endcode
fn sort(
    _: &Lua,
    (a, dim, mode): (Arg, Option<f64>, Option<String>),
) -> mlua::Result<(Matrix, Matrix)> {
    let a = a.0;
    let dim = pick_dim("mat.sort", &a, dim)?;
    let descending = descending(&mode)?;
    let mut values = Vec::new();
    let mut indices = Vec::new();
    for lane in lanes(&a, dim) {
        let mut order: Vec<usize> = (0..lane.len()).collect();
        order.sort_by(|&x, &y| {
            let (x, y) = (lane[x], lane[y]);
            match (x.is_nan(), y.is_nan()) {
                (true, true) => std::cmp::Ordering::Equal,
                (true, false) => std::cmp::Ordering::Greater,
                (false, true) => std::cmp::Ordering::Less,
                _ if descending => y.total_cmp(&x),
                _ => x.total_cmp(&y),
            }
        });
        values.push(order.iter().map(|&k| lane[k]).collect());
        indices.push(order.iter().map(|&k| (k + 1) as f64).collect());
    }
    Ok((
        Matrix(ungather(&a, dim, &values)),
        Matrix(ungather(&a, dim, &indices)),
    ))
}

/// @brief The distinct values, sorted.
///
/// A row vector gives a row, anything else a column.
///
/// @lua mat.unique(A)
/// @lua A:unique()
/// @param A `Matrix|number|number[]|number[][]` Input.
/// @return `Matrix`
fn unique(_: &Lua, a: Arg) -> mlua::Result<Matrix> {
    let a = a.0;
    let mut values = elements(&a);
    values.sort_by(f64::total_cmp);
    values.dedup_by(|x, y| x == y);
    Ok(Matrix(shaped_like(&a, &values)))
}

/// @brief Reverses the order of the columns.
///
/// @lua mat.fliplr(A)
/// @lua A:fliplr()
/// @param A `Matrix|number|number[]|number[][]` Input.
/// @return `Matrix`
fn fliplr(_: &Lua, a: Arg) -> mlua::Result<Matrix> {
    let a = a.0;
    let n = a.ncols();
    Ok(Matrix(M::from_fn(a.nrows(), n, |i, j| a[(i, n - 1 - j)])))
}

/// @brief Reverses the order of the rows.
///
/// @lua mat.flipud(A)
/// @lua A:flipud()
/// @param A `Matrix|number|number[]|number[][]` Input.
/// @return `Matrix`
fn flipud(_: &Lua, a: Arg) -> mlua::Result<Matrix> {
    let a = a.0;
    let m = a.nrows();
    Ok(Matrix(M::from_fn(m, a.ncols(), |i, j| a[(m - 1 - i, j)])))
}

/// @brief Shifts elements circularly by `k` along `dim`.
///
/// Positive `k` moves elements towards higher indices.
///
/// @lua mat.circshift(A, k, dim)
/// @lua A:circshift(k, dim)
/// @param A `Matrix|number|number[]|number[][]` Input.
/// @param k `integer` Shift.
/// @param dim `integer?` 1 or 2; the first that is not 1 by default.
/// @return `Matrix`
fn circshift(_: &Lua, (a, k, dim): (Arg, f64, Option<f64>)) -> mlua::Result<Matrix> {
    let a = a.0;
    let dim = pick_dim("mat.circshift", &a, dim)?;
    let lanes: Vec<Vec<f64>> = lanes(&a, dim)
        .into_iter()
        .map(|lane| {
            let n = lane.len() as i64;
            if n == 0 {
                return lane;
            }
            let k = (k as i64).rem_euclid(n) as usize;
            let mut out = lane.clone();
            out.rotate_right(k);
            out
        })
        .collect();
    Ok(Matrix(ungather(&a, dim, &lanes)))
}

/// `y` (with optional `x`) as columns of samples: `trapz(y)` or
/// `trapz(x, y)`.
fn samples(name: &str, first: Arg, second: Option<Arg>) -> mlua::Result<(Option<Vec<f64>>, M)> {
    let (x, y) = match second {
        Some(y) => (Some(elements(&first.0)), y.0),
        None => (None, first.0),
    };
    let y = if y.nrows() == 1 {
        y.transpose().to_owned()
    } else {
        y
    };
    if let Some(x) = &x
        && x.len() != y.nrows()
    {
        return Err(error(
            name,
            format!("x has {} points but y has {} rows", x.len(), y.nrows()),
        ));
    }
    Ok((x, y))
}

fn step(x: &Option<Vec<f64>>, k: usize) -> f64 {
    x.as_ref().map_or(1.0, |x| x[k + 1] - x[k])
}

/// @brief Integral by the trapezoidal rule: `trapz(y)` (unit spacing) or
/// `trapz(x, y)`.
///
/// A vector `y` gives a number; a matrix integrates each column.
///
/// @lua mat.trapz(x, y)
/// @param x `Matrix|number|number[]|number[][]` Sample points, or `y` when `y` is omitted.
/// @param y `(Matrix|number|number[]|number[][])?` Samples.
/// @return `number|Matrix`
/// @code{.lua}
/// local x = mat.linspace(0, math.pi, 101)
/// print(mat.trapz(x, mat.sin(x))) -- ~2
/// @endcode
fn trapz(lua: &Lua, (first, second): (Arg, Option<Arg>)) -> mlua::Result<Value> {
    let (x, y) = samples("mat.trapz", first, second)?;
    let sums: Vec<f64> = (0..y.ncols())
        .map(|j| {
            let c = y.col_as_slice(j);
            (0..c.len().saturating_sub(1))
                .map(|k| step(&x, k) * (c[k] + c[k + 1]) / 2.0)
                .sum()
        })
        .collect();
    super::matrix::value(lua, M::from_fn(1, sums.len(), |_, j| sums[j]))
}

/// @brief Cumulative trapezoidal integral, starting at 0.
///
/// @lua mat.cumtrapz(x, y)
/// @param x `Matrix|number|number[]|number[][]` Sample points, or `y` when `y` is omitted.
/// @param y `(Matrix|number|number[]|number[][])?` Samples.
/// @return `Matrix` Same size as `y`.
fn cumtrapz(_: &Lua, (first, second): (Arg, Option<Arg>)) -> mlua::Result<Matrix> {
    let row = second.as_ref().unwrap_or(&first).0.nrows() == 1;
    let (x, y) = samples("mat.cumtrapz", first, second)?;
    let mut out = M::zeros(y.nrows(), y.ncols());
    for j in 0..y.ncols() {
        for k in 1..y.nrows() {
            out[(k, j)] = out[(k - 1, j)] + step(&x, k - 1) * (y[(k - 1, j)] + y[(k, j)]) / 2.0;
        }
    }
    Ok(Matrix(if row { out.transpose().to_owned() } else { out }))
}

/// @brief Differences between neighbours, applied `n` times.
///
/// Along a vector's length, or down the columns of a matrix (`dim` 2 for
/// the rows).
///
/// @lua mat.diff(A, n, dim)
/// @lua A:diff(n, dim)
/// @param A `Matrix|number|number[]|number[][]` Input.
/// @param n `integer?` Order, 1 by default.
/// @param dim `integer?` 1 or 2.
/// @return `Matrix`
fn diff(_: &Lua, (a, n, dim): (Arg, Option<f64>, Option<f64>)) -> mlua::Result<Matrix> {
    let mut a = a.0;
    let dim = pick_dim("mat.diff", &a, dim)?;
    for _ in 0..n.unwrap_or(1.0).max(0.0) as usize {
        let (rows, cols) = if dim == 1 {
            (a.nrows().saturating_sub(1), a.ncols())
        } else {
            (a.nrows(), a.ncols().saturating_sub(1))
        };
        a = M::from_fn(rows, cols, |i, j| {
            if dim == 1 {
                a[(i + 1, j)] - a[(i, j)]
            } else {
                a[(i, j + 1)] - a[(i, j)]
            }
        });
    }
    Ok(Matrix(a))
}

/// Turns results back into the shape of the query points.
type Shape = Box<dyn Fn(Vec<f64>) -> mlua::Result<Value>>;

/// `xq` as numbers plus a way to shape results like it: a number gives a
/// number back.
fn query(lua: &Lua, name: &str, xq: &Value) -> mlua::Result<(Vec<f64>, Shape)> {
    if let Some(x) = as_number(xq) {
        return Ok((vec![x], Box::new(|v| Ok(Value::Number(v[0])))));
    }
    let q = to_mat(xq).map_err(|e| error(name, e))?;
    let lua = lua.clone();
    let (rows, cols) = (q.nrows(), q.ncols());
    Ok((
        elements(&q),
        Box::new(move |v| {
            let m = M::from_fn(rows, cols, |i, j| v[j * rows + i]);
            lua.create_userdata(Matrix(m)).map(Value::UserData)
        }),
    ))
}

/// @brief Linear interpolation of the samples `(x, y)` at `xq`.
///
/// `x` must be strictly monotonic. Points outside its range give NaN.
/// The result has the shape of `xq`; a number gives a number.
///
/// @lua mat.interp1(x, y, xq)
/// @param x `Matrix|number|number[]|number[][]` Sample points.
/// @param y `Matrix|number|number[]|number[][]` Sample values.
/// @param xq `Matrix|number|number[]|number[][]` Query points.
/// @return `Matrix|number`
/// @code{.lua}
/// print(mat.interp1({0, 1, 2}, {0, 10, 0}, 0.25)) -- 2.5
/// @endcode
fn interp1(lua: &Lua, (x, y, xq): (Arg, Arg, Value)) -> mlua::Result<Value> {
    let name = "mat.interp1";
    let (mut x, mut y) = (elements(&x.0), elements(&y.0));
    if x.len() != y.len() || x.len() < 2 {
        return Err(error(
            name,
            format!(
                "x and y must have the same length of at least 2, got {} and {}",
                x.len(),
                y.len()
            ),
        ));
    }
    if x[0] > x[1] {
        x.reverse();
        y.reverse();
    }
    if x.windows(2)
        .any(|w| w[0] >= w[1] || w[0].is_nan() || w[1].is_nan())
    {
        return Err(error(name, "x must be strictly monotonic"));
    }
    let (points, shape) = query(lua, name, &xq)?;
    let values = points
        .iter()
        .map(|&q| {
            if !(x[0] <= q && q <= x[x.len() - 1]) {
                return f64::NAN;
            }
            let k = x.partition_point(|&p| p <= q).clamp(1, x.len() - 1);
            let t = (q - x[k - 1]) / (x[k] - x[k - 1]);
            y[k - 1] + t * (y[k] - y[k - 1])
        })
        .collect();
    shape(values)
}

/// @brief Least-squares polynomial fit of degree `n`.
///
/// @lua mat.polyfit(x, y, n)
/// @param x `Matrix|number|number[]|number[][]` Sample points.
/// @param y `Matrix|number|number[]|number[][]` Sample values.
/// @param n `integer` Degree.
/// @return `Matrix` Coefficients as a row, highest power first.
/// @code{.lua}
/// local p = mat.polyfit({0, 1, 2, 3}, {1, 3, 7, 13}, 2) -- [1 1 1]
/// @endcode
fn polyfit(_: &Lua, (x, y, n): (Arg, Arg, f64)) -> mlua::Result<Matrix> {
    let name = "mat.polyfit";
    let (x, y) = (elements(&x.0), elements(&y.0));
    if x.len() != y.len() {
        return Err(error(
            name,
            format!("x and y have {} and {} points", x.len(), y.len()),
        ));
    }
    if n.fract() != 0.0 || n < 0.0 || n as usize >= x.len().max(1) {
        return Err(error(
            name,
            format!(
                "the degree must be an integer from 0 to {}, got {n}",
                x.len().saturating_sub(1)
            ),
        ));
    }
    let n = n as usize;
    let vandermonde = M::from_fn(x.len(), n + 1, |i, j| x[i].powi((n - j) as i32));
    let mut rhs = column(&y);
    vandermonde.col_piv_qr().solve_lstsq_in_place(rhs.as_mut());
    Ok(Matrix(M::from_fn(1, n + 1, |_, j| rhs[(j, 0)])))
}

/// @brief Evaluates the polynomial `p` (highest power first) at `x`.
///
/// The result has the shape of `x`; a number gives a number.
///
/// @lua mat.polyval(p, x)
/// @param p `Matrix|number|number[]|number[][]` Coefficients.
/// @param x `Matrix|number|number[]|number[][]` Points.
/// @return `Matrix|number`
fn polyval(lua: &Lua, (p, x): (Arg, Value)) -> mlua::Result<Value> {
    let p = elements(&p.0);
    let (points, shape) = query(lua, "mat.polyval", &x)?;
    shape(
        points
            .iter()
            .map(|&x| p.iter().fold(0.0, |acc, c| acc * x + c))
            .collect(),
    )
}

/// @brief Roots of the polynomial `p` (highest power first).
///
/// The eigenvalues of the companion matrix, as MATLAB computes them; roots
/// can be complex, so this returns their real and imaginary parts as two
/// columns.
///
/// @lua mat.roots(p)
/// @param p `Matrix|number|number[]|number[][]` Coefficients.
/// @return `Matrix` Real parts.
/// @return `Matrix` Imaginary parts.
/// @code{.lua}
/// local re, im = mat.roots{1, -3, 2} -- re = { 2; 1 }, im = { 0; 0 }
/// @endcode
fn roots(_: &Lua, p: Arg) -> mlua::Result<(Matrix, Matrix)> {
    let p = p.0;
    if !is_vector(&p) && p.nrows() * p.ncols() > 0 {
        return Err(error(
            "mat.roots",
            format!("expected a vector, got {}", size(&p)),
        ));
    }
    let mut c = elements(&p);
    while c.first() == Some(&0.0) {
        c.remove(0);
    }
    let mut zeros = 0;
    while c.len() > 1 && c.last() == Some(&0.0) {
        c.pop();
        zeros += 1;
    }
    let n = c.len().saturating_sub(1);
    let (mut re, mut im) = (Vec::new(), Vec::new());
    if n > 0 {
        let companion = M::from_fn(n, n, |i, j| {
            if i == 0 {
                -c[j + 1] / c[0]
            } else if i == j + 1 {
                1.0
            } else {
                0.0
            }
        });
        let evd = faer::linalg::solvers::Eigen::new_from_real(companion.as_ref())
            .map_err(|_| error("mat.roots", "the eigenvalues did not converge"))?;
        for z in evd.S().column_vector().iter() {
            re.push(z.re);
            im.push(z.im);
        }
    }
    re.extend(std::iter::repeat_n(0.0, zeros));
    im.extend(std::iter::repeat_n(0.0, zeros));
    Ok((Matrix(column(&re)), Matrix(column(&im))))
}

pub(super) fn register(lua: &Lua, t: &Table) -> mlua::Result<()> {
    t.raw_set("find", function(lua, "mat.find", find)?)?;
    t.raw_set("sort", function(lua, "mat.sort", sort)?)?;
    t.raw_set("unique", function(lua, "mat.unique", unique)?)?;
    t.raw_set("fliplr", function(lua, "mat.fliplr", fliplr)?)?;
    t.raw_set("flipud", function(lua, "mat.flipud", flipud)?)?;
    t.raw_set("circshift", function(lua, "mat.circshift", circshift)?)?;
    t.raw_set("trapz", function(lua, "mat.trapz", trapz)?)?;
    t.raw_set("cumtrapz", function(lua, "mat.cumtrapz", cumtrapz)?)?;
    t.raw_set("diff", function(lua, "mat.diff", diff)?)?;
    t.raw_set("interp1", function(lua, "mat.interp1", interp1)?)?;
    t.raw_set("polyfit", function(lua, "mat.polyfit", polyfit)?)?;
    t.raw_set("polyval", function(lua, "mat.polyval", polyval)?)?;
    t.raw_set("roots", function(lua, "mat.roots", roots)?)?;
    Ok(())
}
