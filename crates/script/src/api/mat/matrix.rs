//! @luamodule Matrix
//!
//! A dense real matrix, stored column-major. Matrices come from the `mat`
//! module; every `mat` function that takes a matrix first is also a method,
//! so `A:inv()` is `mat.inv(A)`. Wherever a matrix is expected, a number
//! (a 1x1 matrix) or a table of rows works too.
//!
//! Operators follow MATLAB: `A + B`, `A - B` and `-A` work element-wise and
//! broadcast scalars and singleton dimensions; `A * B` is the matrix product
//! (element-wise with a scalar); `A / B` is `A * inv(B)`, solved without the
//! inverse; `A % B` is `mat.mod`; `A ^ k` is the matrix power for an integer
//! `k`; `A == B` holds when both have the same size and elements. `#A` is
//! the number of elements, `A[k]` reads and `A[k] = x` writes the `k`-th
//! element in column-major order, and `A(i, j)` is `A:get(i, j)` or, with
//! index lists or `':'`, `A:sub(rows, cols)`. `A.T` is the transpose.
//! `print(A)` shows the matrix the way MATLAB does.
//!
//! Matrices are references: `B = A` shares one matrix, so `B:set(...)` also
//! changes `A`. Use `A:copy()` for an independent copy.
//!
//! @luaoperator add(Matrix|number): Matrix
//! @luaoperator sub(Matrix|number): Matrix
//! @luaoperator mul(Matrix|number): Matrix
//! @luaoperator div(Matrix|number): Matrix
//! @luaoperator mod(Matrix|number): Matrix
//! @luaoperator pow(number): Matrix
//! @luaoperator unm: Matrix
//! @luaoperator len: integer
//! @luaoperator call(integer|integer[]|Matrix|string, (integer|integer[]|Matrix|string)?): number|Matrix

use std::fmt::Display;

use faer::Mat;
use mlua::{AnyUserData, Lua, MetaMethod, MultiValue, Table, UserData, UserDataMethods, Value};

use super::{arith, format, index};
use crate::config::as_number;

/// The dense matrix type used throughout.
pub(crate) type M = Mat<f64>;

/// Registry key of the table `Matrix` methods are looked up in.
pub(super) const METHODS: &str = "pipeline.mat.methods";

/// The `Matrix` userdata.
#[derive(Debug, Clone)]
pub(crate) struct Matrix(pub M);

/// A matrix argument: a `Matrix`, a number (1x1) or a table of rows.
#[derive(Debug, Clone)]
pub(crate) struct Arg(pub M);

impl mlua::FromLua for Arg {
    fn from_lua(value: Value, _: &Lua) -> mlua::Result<Self> {
        to_mat(&value).map(Arg)
    }
}

/// `"3x2"`.
pub(super) fn size(a: &M) -> String {
    format!("{}x{}", a.nrows(), a.ncols())
}

/// An error prefixed with the function that raised it.
pub(super) fn error(name: &str, message: impl Display) -> mlua::Error {
    mlua::Error::runtime(format!("{name}: {message}"))
}

pub(super) fn is_vector(a: &M) -> bool {
    a.nrows() == 1 || a.ncols() == 1
}

/// The elements in column-major order.
pub(super) fn elements(a: &M) -> Vec<f64> {
    (0..a.ncols())
        .flat_map(|j| a.col_as_slice(j).iter().copied())
        .collect()
}

/// A column vector of `values`.
pub(super) fn column(values: &[f64]) -> M {
    M::from_fn(values.len(), 1, |i, _| values[i])
}

/// `values` shaped like the vector `like`: a row for a row vector, a column
/// otherwise.
pub(super) fn shaped_like(like: &M, values: &[f64]) -> M {
    if like.nrows() == 1 && like.ncols() != 1 {
        M::from_fn(1, values.len(), |_, j| values[j])
    } else {
        column(values)
    }
}

/// A 1x1 result as a number, anything else as a matrix.
pub(super) fn value(lua: &Lua, a: M) -> mlua::Result<Value> {
    if a.nrows() == 1 && a.ncols() == 1 {
        Ok(Value::Number(a[(0, 0)]))
    } else {
        lua.create_userdata(Matrix(a)).map(Value::UserData)
    }
}

fn conversion(from: &Value, message: impl Into<String>) -> mlua::Error {
    mlua::Error::FromLuaConversionError {
        from: from.type_name(),
        to: "Matrix".to_owned(),
        message: Some(message.into()),
    }
}

/// Converts a matrix-like Lua value.
pub(crate) fn to_mat(value: &Value) -> mlua::Result<M> {
    if let Some(n) = as_number(value) {
        return Ok(M::full(1, 1, n));
    }
    match value {
        Value::UserData(ud) => match ud.borrow::<Matrix>() {
            Ok(m) => Ok(m.0.clone()),
            Err(_) => Err(conversion(value, "expected a matrix, number or table")),
        },
        Value::Table(t) => from_rows(t).map_err(|e| conversion(value, e)),
        _ => Err(conversion(value, "expected a matrix, number or table")),
    }
}

/// A table of rows: each entry is a row (a table of numbers and matrices,
/// concatenated horizontally) or a number or matrix stacked as it is, so a
/// flat list of numbers is a column vector.
fn from_rows(t: &Table) -> Result<M, String> {
    let mut rows = Vec::new();
    for (r, entry) in t.sequence_values::<Value>().enumerate() {
        let entry = entry.map_err(|e| e.to_string())?;
        let row = match &entry {
            Value::Table(row) => {
                let mut parts = Vec::new();
                for (c, item) in row.sequence_values::<Value>().enumerate() {
                    let item = item.map_err(|e| e.to_string())?;
                    parts.push(
                        element(&item)
                            .map_err(|e| format!("row {}, column {}: {e}", r + 1, c + 1))?,
                    );
                }
                concat(&parts, false).map_err(|e| format!("row {}: {e}", r + 1))?
            }
            other => element(other).map_err(|e| format!("entry {}: {e}", r + 1))?,
        };
        rows.push(row);
    }
    concat(&rows, true)
}

/// A number or a matrix inside a table of rows.
fn element(value: &Value) -> Result<M, String> {
    if let Some(n) = as_number(value) {
        return Ok(M::full(1, 1, n));
    }
    match value {
        Value::UserData(ud) => ud
            .borrow::<Matrix>()
            .map(|m| m.0.clone())
            .map_err(|_| "expected a number or matrix, got userdata".to_owned()),
        other => Err(format!(
            "expected a number or matrix, got {}",
            other.type_name()
        )),
    }
}

/// Concatenates vertically or horizontally, skipping empty matrices like
/// MATLAB's `[]`.
pub(super) fn concat(parts: &[M], vertical: bool) -> Result<M, String> {
    let parts: Vec<&M> = parts
        .iter()
        .filter(|p| p.nrows() > 0 && p.ncols() > 0)
        .collect();
    let Some(first) = parts.first() else {
        return Ok(M::zeros(0, 0));
    };
    let fixed = |m: &M| if vertical { m.ncols() } else { m.nrows() };
    if let Some(bad) = parts.iter().find(|p| fixed(p) != fixed(first)) {
        return Err(format!(
            "dimensions {} and {} are not consistent",
            size(first),
            size(bad)
        ));
    }
    let total: usize = parts
        .iter()
        .map(|p| if vertical { p.nrows() } else { p.ncols() })
        .sum();
    let (rows, cols) = if vertical {
        (total, first.ncols())
    } else {
        (first.nrows(), total)
    };
    let mut out = M::zeros(rows, cols);
    let mut at = 0;
    for p in parts {
        if vertical {
            out.as_mut()
                .submatrix_mut(at, 0, p.nrows(), cols)
                .copy_from(p.as_ref());
            at += p.nrows();
        } else {
            out.as_mut()
                .submatrix_mut(0, at, rows, p.ncols())
                .copy_from(p.as_ref());
            at += p.ncols();
        }
    }
    Ok(out)
}

impl UserData for Matrix {
    fn add_methods<T: UserDataMethods<Self>>(methods: &mut T) {
        methods.add_meta_function(MetaMethod::Index, index::meta_index);
        methods.add_meta_function(MetaMethod::NewIndex, index::meta_new_index);
        methods.add_meta_function(MetaMethod::Call, |lua, args: MultiValue| {
            index::meta_call(lua, args)
        });
        methods.add_meta_function(MetaMethod::Add, arith::add);
        methods.add_meta_function(MetaMethod::Sub, arith::sub);
        methods.add_meta_function(MetaMethod::Mul, arith::mul);
        methods.add_meta_function(MetaMethod::Div, arith::div);
        methods.add_meta_function(MetaMethod::Mod, arith::modulo);
        methods.add_meta_function(MetaMethod::Pow, arith::mpower);
        methods.add_meta_function(MetaMethod::Unm, |_, (a, _): (Arg, Value)| Ok(Matrix(-&a.0)));
        methods.add_meta_function(MetaMethod::Eq, |_, (a, b): (AnyUserData, AnyUserData)| {
            let (a, b) = (a.borrow::<Matrix>()?, b.borrow::<Matrix>()?);
            Ok(a.0 == b.0)
        });
        methods.add_meta_method(MetaMethod::Len, |_, this, ()| {
            Ok(this.0.nrows() * this.0.ncols())
        });
        methods.add_meta_method(MetaMethod::ToString, |_, this, ()| {
            Ok(format::format(&this.0))
        });
    }
}
