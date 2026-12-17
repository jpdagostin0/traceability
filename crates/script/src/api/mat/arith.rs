//! Arithmetic operators and element-wise functions.

use faer::linalg::solvers::Solve;
use mlua::{Function, Lua, Table, Value};

use super::linalg::{solve_matrix, square};
use super::matrix::{Arg, M, Matrix, error, size};
use crate::api::function;
use crate::config::as_number;

/// `f` applied to `a` and `b` broadcast to a common size: each dimension
/// must agree or be 1 in one of them (MATLAB's implicit expansion).
pub(super) fn broadcast(name: &str, a: &M, b: &M, f: impl Fn(f64, f64) -> f64) -> mlua::Result<M> {
    let dim = |x: usize, y: usize| match (x, y) {
        _ if x == y => Some(x),
        (1, y) => Some(y),
        (x, 1) => Some(x),
        _ => None,
    };
    let (Some(rows), Some(cols)) = (dim(a.nrows(), b.nrows()), dim(a.ncols(), b.ncols())) else {
        return Err(error(
            name,
            format!("sizes {} and {} are not compatible", size(a), size(b)),
        ));
    };
    let at = |m: &M, i: usize, j: usize| {
        m[(
            if m.nrows() == 1 { 0 } else { i },
            if m.ncols() == 1 { 0 } else { j },
        )]
    };
    Ok(M::from_fn(rows, cols, |i, j| f(at(a, i, j), at(b, i, j))))
}

pub(super) fn map(a: &M, f: impl Fn(f64) -> f64) -> M {
    M::from_fn(a.nrows(), a.ncols(), |i, j| f(a[(i, j)]))
}

fn is_scalar(a: &M) -> bool {
    a.nrows() == 1 && a.ncols() == 1
}

/// @brief Adds element-wise, broadcasting scalars: `A + B`.
///
/// @lua mat.plus(A, B)
/// @lua A:plus(B)
/// @param A `Matrix|number|number[]|number[][]` Left operand.
/// @param B `Matrix|number|number[]|number[][]` Right operand.
/// @return `Matrix`
pub(super) fn add(_: &Lua, (a, b): (Arg, Arg)) -> mlua::Result<Matrix> {
    broadcast("mat.plus", &a.0, &b.0, |x, y| x + y).map(Matrix)
}

/// @brief Subtracts element-wise, broadcasting scalars: `A - B`.
///
/// @lua mat.minus(A, B)
/// @lua A:minus(B)
/// @param A `Matrix|number|number[]|number[][]` Left operand.
/// @param B `Matrix|number|number[]|number[][]` Right operand.
/// @return `Matrix`
pub(super) fn sub(_: &Lua, (a, b): (Arg, Arg)) -> mlua::Result<Matrix> {
    broadcast("mat.minus", &a.0, &b.0, |x, y| x - y).map(Matrix)
}

/// @brief Matrix product `A * B`; with a scalar operand, scales.
///
/// @lua mat.mul(A, B)
/// @lua A:mul(B)
/// @param A `Matrix|number|number[]|number[][]` Left operand, `m x k`.
/// @param B `Matrix|number|number[]|number[][]` Right operand, `k x n`.
/// @return `Matrix` `m x n`.
/// @code{.lua}
/// local y = mat{{1, 2}, {3, 4}} * mat{1, 1} -- { 3; 7 }
/// @endcode
pub(super) fn mul(_: &Lua, (a, b): (Arg, Arg)) -> mlua::Result<Matrix> {
    let (a, b) = (a.0, b.0);
    if is_scalar(&a) || is_scalar(&b) {
        return broadcast("mat.mul", &a, &b, |x, y| x * y).map(Matrix);
    }
    if a.ncols() != b.nrows() {
        return Err(error(
            "mat.mul",
            format!(
                "inner dimensions {} and {} do not agree",
                size(&a),
                size(&b)
            ),
        ));
    }
    Ok(Matrix(&a * &b))
}

/// @brief Right division `A / B = A * inv(B)`, solved without the inverse.
///
/// With a scalar `B` it divides every element.
///
/// @lua mat.div(A, B)
/// @lua A:div(B)
/// @param A `Matrix|number|number[]|number[][]` Dividend.
/// @param B `Matrix|number|number[]|number[][]` Divisor.
/// @return `Matrix`
pub(super) fn div(_: &Lua, (a, b): (Arg, Arg)) -> mlua::Result<Matrix> {
    let (a, b) = (a.0, b.0);
    if is_scalar(&b) {
        return broadcast("mat.div", &a, &b, |x, y| x / y).map(Matrix);
    }
    if a.ncols() != b.ncols() {
        return Err(error(
            "mat.div",
            format!("dimensions {} and {} do not agree", size(&a), size(&b)),
        ));
    }
    // A / B = (B' \ A')'
    let x = solve_matrix(
        "mat.div",
        &b.transpose().to_owned(),
        &a.transpose().to_owned(),
    )?;
    Ok(Matrix(x.transpose().to_owned()))
}

/// @brief Matrix power `A ^ k` for a square `A` and an integer `k`.
///
/// Negative powers invert first. A 1x1 `A` takes any exponent.
///
/// @lua mat.mpower(A, k)
/// @lua A:mpower(k)
/// @param A `Matrix|number|number[]|number[][]` Square matrix.
/// @param k `integer` Exponent.
/// @return `Matrix`
pub(super) fn mpower(_: &Lua, (a, k): (Arg, Value)) -> mlua::Result<Matrix> {
    let a = a.0;
    let Some(k) = as_number(&k) else {
        return Err(error(
            "mat.mpower",
            format!("the exponent must be a number, got {}", k.type_name()),
        ));
    };
    if is_scalar(&a) {
        return Ok(Matrix(M::full(1, 1, a[(0, 0)].powf(k))));
    }
    square("mat.mpower", &a)?;
    if k.fract() != 0.0 || !k.is_finite() {
        return Err(error("mat.mpower", "the exponent must be an integer"));
    }
    let base = if k < 0.0 {
        let lu = a.partial_piv_lu();
        super::linalg::check_lu("mat.mpower", &lu)?;
        lu.solve(M::identity(a.nrows(), a.nrows()))
    } else {
        a
    };
    let mut n = k.abs() as u64;
    let mut result = M::identity(base.nrows(), base.nrows());
    let mut power = base;
    while n > 0 {
        if n & 1 == 1 {
            result = &result * &power;
        }
        n >>= 1;
        if n > 0 {
            power = &power * &power;
        }
    }
    Ok(Matrix(result))
}

/// @brief Element-wise product (MATLAB `A .* B`).
///
/// @lua mat.emul(A, B)
/// @lua A:emul(B)
/// @param A `Matrix|number|number[]|number[][]` Left operand.
/// @param B `Matrix|number|number[]|number[][]` Right operand.
/// @return `Matrix`
pub(super) fn emul(_: &Lua, (a, b): (Arg, Arg)) -> mlua::Result<Matrix> {
    broadcast("mat.emul", &a.0, &b.0, |x, y| x * y).map(Matrix)
}

/// @brief Element-wise quotient (MATLAB `A ./ B`).
///
/// @lua mat.ediv(A, B)
/// @lua A:ediv(B)
/// @param A `Matrix|number|number[]|number[][]` Dividend.
/// @param B `Matrix|number|number[]|number[][]` Divisor.
/// @return `Matrix`
pub(super) fn ediv(_: &Lua, (a, b): (Arg, Arg)) -> mlua::Result<Matrix> {
    broadcast("mat.ediv", &a.0, &b.0, |x, y| x / y).map(Matrix)
}

/// @brief Element-wise power (MATLAB `A .^ p`).
///
/// @lua mat.epow(A, p)
/// @lua A:epow(p)
/// @param A `Matrix|number|number[]|number[][]` Bases.
/// @param p `Matrix|number|number[]|number[][]` Exponents.
/// @return `Matrix`
pub(super) fn epow(_: &Lua, (a, p): (Arg, Arg)) -> mlua::Result<Matrix> {
    broadcast("mat.epow", &a.0, &p.0, f64::powf).map(Matrix)
}

/// @brief Remainder after floored division, with the sign of `B`; `mod(a, 0) = a`.
///
/// `A % B` calls it.
///
/// @lua mat.mod(A, B)
/// @lua A:mod(B)
/// @param A `Matrix|number|number[]|number[][]` Dividend.
/// @param B `Matrix|number|number[]|number[][]` Divisor.
/// @return `Matrix`
pub(super) fn modulo(_: &Lua, (a, b): (Arg, Arg)) -> mlua::Result<Matrix> {
    broadcast("mat.mod", &a.0, &b.0, |x, y| {
        if y == 0.0 { x } else { x - (x / y).floor() * y }
    })
    .map(Matrix)
}

/// @brief Remainder after truncated division, with the sign of `A`.
///
/// @lua mat.rem(A, B)
/// @lua A:rem(B)
/// @param A `Matrix|number|number[]|number[][]` Dividend.
/// @param B `Matrix|number|number[]|number[][]` Divisor.
/// @return `Matrix`
pub(super) fn rem(_: &Lua, (a, b): (Arg, Arg)) -> mlua::Result<Matrix> {
    broadcast("mat.rem", &a.0, &b.0, |x, y| x - (x / y).trunc() * y).map(Matrix)
}

/// @brief Four-quadrant arc tangent of `Y ./ X`, element-wise.
///
/// @lua mat.atan2(Y, X)
/// @param Y `Matrix|number|number[]|number[][]` Ordinates.
/// @param X `Matrix|number|number[]|number[][]` Abscissas.
/// @return `Matrix`
pub(super) fn atan2(_: &Lua, (y, x): (Arg, Arg)) -> mlua::Result<Matrix> {
    broadcast("mat.atan2", &y.0, &x.0, f64::atan2).map(Matrix)
}

/// @brief Calls `fn(x, i, j)` for every element and collects the results.
///
/// @lua mat.map(A, fn)
/// @lua A:map(fn)
/// @param A `Matrix|number|number[]|number[][]` Input.
/// @param fn `fun(x: number, i: integer, j: integer): number` Maps an element.
/// @return `Matrix` Same size as `A`.
/// @code{.lua}
/// local B = A:map(function(x) return x > 0 and x or 0 end)
/// @endcode
pub(super) fn map_fn(_: &Lua, (a, f): (Arg, Function)) -> mlua::Result<Matrix> {
    let a = a.0;
    let mut out = M::zeros(a.nrows(), a.ncols());
    for j in 0..a.ncols() {
        for i in 0..a.nrows() {
            let v: Value = f.call((a[(i, j)], i + 1, j + 1))?;
            out[(i, j)] = as_number(&v).ok_or_else(|| {
                error(
                    "mat.map",
                    format!("fn must return a number, got {}", v.type_name()),
                )
            })?;
        }
    }
    Ok(Matrix(out))
}

fn sign(x: f64) -> f64 {
    if x > 0.0 {
        1.0
    } else if x < 0.0 {
        -1.0
    } else {
        x
    }
}

/// A named element-wise function of one argument.
type Unary = (&'static str, fn(f64) -> f64);

const UNARY: &[Unary] = &[
    ("abs", f64::abs),
    ("sqrt", f64::sqrt),
    ("exp", f64::exp),
    ("log", f64::ln),
    ("log2", f64::log2),
    ("log10", f64::log10),
    ("sin", f64::sin),
    ("cos", f64::cos),
    ("tan", f64::tan),
    ("asin", f64::asin),
    ("acos", f64::acos),
    ("atan", f64::atan),
    ("sinh", f64::sinh),
    ("cosh", f64::cosh),
    ("tanh", f64::tanh),
    ("floor", f64::floor),
    ("ceil", f64::ceil),
    ("round", f64::round),
    ("fix", f64::trunc),
    ("sign", sign),
];

/// @brief Applies a scalar function to every element.
///
/// `abs sqrt exp log log2 log10 sin cos tan asin acos atan sinh cosh tanh
/// floor ceil round fix sign`. `round` rounds halves away from zero, `fix`
/// towards zero; `sqrt` and `log` of negative numbers give NaN. A number
/// argument gives a number back.
///
/// @lua mat.abs(A)
/// @lua mat.sqrt(A)
/// @lua mat.exp(A)
/// @lua mat.log(A)
/// @lua mat.log2(A)
/// @lua mat.log10(A)
/// @lua mat.sin(A)
/// @lua mat.cos(A)
/// @lua mat.tan(A)
/// @lua mat.asin(A)
/// @lua mat.acos(A)
/// @lua mat.atan(A)
/// @lua mat.sinh(A)
/// @lua mat.cosh(A)
/// @lua mat.tanh(A)
/// @lua mat.floor(A)
/// @lua mat.ceil(A)
/// @lua mat.round(A)
/// @lua mat.fix(A)
/// @lua mat.sign(A)
/// @lua A:abs()
/// @lua A:sqrt()
/// @lua A:exp()
/// @lua A:log()
/// @lua A:round()
/// @param A `Matrix|number|number[]|number[][]` Input.
/// @return `Matrix|number` Same size as `A`.
/// @code{.lua}
/// local y = mat.sin(mat.linspace(0, math.pi, 5))
/// @endcode
pub(super) fn add_unary(lua: &Lua, table: &Table) -> mlua::Result<()> {
    for &(name, f) in UNARY {
        table.raw_set(
            name,
            lua.create_function(move |lua, value: Value| match as_number(&value) {
                Some(x) => Ok(Value::Number(f(x))),
                None => {
                    let a = super::matrix::to_mat(&value)
                        .map_err(|e| error(&format!("mat.{name}"), e))?;
                    lua.create_userdata(Matrix(map(&a, f))).map(Value::UserData)
                }
            })?,
        )?;
    }
    Ok(())
}

/// Binary element-wise functions registered on the module.
pub(super) fn add_binary(lua: &Lua, table: &Table) -> mlua::Result<()> {
    table.raw_set("plus", function(lua, "mat.plus", add)?)?;
    table.raw_set("minus", function(lua, "mat.minus", sub)?)?;
    table.raw_set("mul", function(lua, "mat.mul", mul)?)?;
    table.raw_set("div", function(lua, "mat.div", div)?)?;
    table.raw_set("mpower", function(lua, "mat.mpower", mpower)?)?;
    table.raw_set("emul", function(lua, "mat.emul", emul)?)?;
    table.raw_set("ediv", function(lua, "mat.ediv", ediv)?)?;
    table.raw_set("epow", function(lua, "mat.epow", epow)?)?;
    table.raw_set("mod", function(lua, "mat.mod", modulo)?)?;
    table.raw_set("rem", function(lua, "mat.rem", rem)?)?;
    table.raw_set("atan2", function(lua, "mat.atan2", atan2)?)?;
    table.raw_set("map", function(lua, "mat.map", map_fn)?)?;
    Ok(())
}
