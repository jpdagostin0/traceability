//! Element access, slicing, sizes and conversions back to Lua tables.

use mlua::{AnyUserData, Lua, MultiValue, Table, UserDataRef, UserDataRefMut, Value};

use super::matrix::{
    Arg, M, METHODS, Matrix, elements, error, is_vector, shaped_like, size, to_mat,
};
use crate::api::function;
use crate::config::as_number;

/// A 1-based index as 0-based, checked against `len`.
fn one_index(name: &str, what: &str, k: f64, a: &M, len: usize) -> mlua::Result<usize> {
    if k.fract() == 0.0 && k >= 1.0 && k <= len as f64 {
        Ok(k as usize - 1)
    } else {
        Err(error(
            name,
            format!(
                "{what}index {k} is out of range for {} (1 to {len})",
                size(a)
            ),
        ))
    }
}

/// The 0-based indices an index argument selects: a number, a list of
/// numbers, a vector, or `':'` for all `len` of them.
fn selection(name: &str, what: &str, value: &Value, a: &M, len: usize) -> mlua::Result<Vec<usize>> {
    if let Some(k) = as_number(value) {
        return Ok(vec![one_index(name, what, k, a, len)?]);
    }
    if let Value::String(s) = value
        && s.as_bytes().as_ref() == b":"
    {
        return Ok((0..len).collect());
    }
    let list = match value {
        Value::Table(_) | Value::UserData(_) => to_mat(value)
            .map(|m| elements(&m))
            .map_err(|_| error(name, format!("{what}indices must be numbers")))?,
        other => {
            return Err(error(
                name,
                format!(
                    "{what}indices must be a number, a list, a vector or ':', got {}",
                    other.type_name()
                ),
            ));
        }
    };
    list.into_iter()
        .map(|k| one_index(name, what, k, a, len))
        .collect()
}

/// Linear index `k` (0-based, column-major) as row and column.
fn split(a: &M, k: usize) -> (usize, usize) {
    (k % a.nrows(), k / a.nrows())
}

fn read(name: &str, a: &M, i: f64, j: Option<f64>) -> mlua::Result<f64> {
    match j {
        Some(j) => {
            let i = one_index(name, "row ", i, a, a.nrows())?;
            let j = one_index(name, "column ", j, a, a.ncols())?;
            Ok(a[(i, j)])
        }
        None => {
            let k = one_index(name, "", i, a, a.nrows() * a.ncols())?;
            Ok(a[split(a, k)])
        }
    }
}

/// @brief One element, by row and column or by linear (column-major) index.
///
/// `A(i, j)` does the same.
///
/// @lua A:get(i, j)
/// @lua mat.get(A, i, j)
/// @param A `Matrix` The matrix.
/// @param i `integer` Row, or the linear index when `j` is omitted.
/// @param j `integer?` Column.
/// @return `number`
fn get(_: &Lua, (a, i, j): (UserDataRef<Matrix>, f64, Option<f64>)) -> mlua::Result<f64> {
    read("mat.get", &a.0, i, j)
}

/// @brief Sets one element in place, by row and column or linear index.
///
/// @lua A:set(i, j, x)
/// @lua mat.set(A, i, j, x)
/// @param A `Matrix` The matrix.
/// @param i `integer` Row, or the linear index with two arguments.
/// @param j `integer` Column, or the value with two arguments.
/// @param x `number?` Value.
/// @code{.lua}
/// A:set(2, 3, 7)
/// v:set(4, 1.5) -- linear index
/// @endcode
fn set(
    _: &Lua,
    (mut a, i, j, x): (UserDataRefMut<Matrix>, f64, f64, Option<f64>),
) -> mlua::Result<()> {
    let a = &mut a.0;
    let (at, x) = match x {
        Some(x) => (
            (
                one_index("mat.set", "row ", i, a, a.nrows())?,
                one_index("mat.set", "column ", j, a, a.ncols())?,
            ),
            x,
        ),
        None => (
            split(a, one_index("mat.set", "", i, a, a.nrows() * a.ncols())?),
            j,
        ),
    };
    a[at] = x;
    Ok(())
}

/// @brief Row `i` as a `1 x n` matrix.
///
/// @lua A:row(i)
/// @lua mat.row(A, i)
/// @param A `Matrix` The matrix.
/// @param i `integer` Row.
/// @return `Matrix`
fn row(_: &Lua, (a, i): (UserDataRef<Matrix>, f64)) -> mlua::Result<Matrix> {
    let a = &a.0;
    let i = one_index("mat.row", "row ", i, a, a.nrows())?;
    Ok(Matrix(M::from_fn(1, a.ncols(), |_, j| a[(i, j)])))
}

/// @brief Column `j` as an `m x 1` matrix.
///
/// @lua A:col(j)
/// @lua mat.col(A, j)
/// @param A `Matrix` The matrix.
/// @param j `integer` Column.
/// @return `Matrix`
fn col(_: &Lua, (a, j): (UserDataRef<Matrix>, f64)) -> mlua::Result<Matrix> {
    let a = &a.0;
    let j = one_index("mat.col", "column ", j, a, a.ncols())?;
    Ok(Matrix(M::from_fn(a.nrows(), 1, |i, _| a[(i, j)])))
}

fn slice(name: &str, a: &M, rows: &Value, cols: Option<&Value>) -> mlua::Result<M> {
    match cols {
        Some(cols) => {
            let r = selection(name, "row ", rows, a, a.nrows())?;
            let c = selection(name, "column ", cols, a, a.ncols())?;
            Ok(M::from_fn(r.len(), c.len(), |i, j| a[(r[i], c[j])]))
        }
        None => {
            let k = selection(name, "", rows, a, a.nrows() * a.ncols())?;
            let values: Vec<f64> = k.iter().map(|&k| a[split(a, k)]).collect();
            Ok(shaped_like(a, &values))
        }
    }
}

/// @brief A submatrix, like MATLAB's `A(rows, cols)`.
///
/// `rows` and `cols` are each a number, a list `{ 1, 3 }`, a vector such
/// as `mat.range(2, 3)`, or `':'` for all. With only `rows`, it is a list
/// of linear indices and the result is a vector. `A(rows, cols)` does the
/// same.
///
/// @lua A:sub(rows, cols)
/// @lua mat.sub(A, rows, cols)
/// @param A `Matrix` The matrix.
/// @param rows `integer|integer[]|Matrix|string` Rows (or linear indices).
/// @param cols `(integer|integer[]|Matrix|string)?` Columns.
/// @return `Matrix`
/// @code{.lua}
/// local B = A:sub(mat.range(2, 3), ':') -- MATLAB A(2:3, :)
/// local c = A:sub(':', A:cols())        -- the last column
/// @endcode
fn sub(_: &Lua, (a, rows, cols): (UserDataRef<Matrix>, Value, Value)) -> mlua::Result<Matrix> {
    let cols = (!cols.is_nil()).then_some(&cols);
    slice("mat.sub", &a.0, &rows, cols).map(Matrix)
}

/// @brief Assigns a block in place, like MATLAB's `A(rows, cols) = B`.
///
/// Takes the same index forms as `A:sub`. `B` is a number (assigned to
/// every selected element) or has the selected size; with linear indices,
/// any shape with that many elements.
///
/// @lua A:setsub(rows, cols, B)
/// @lua mat.setsub(A, rows, cols, B)
/// @param A `Matrix` The matrix.
/// @param rows `integer|integer[]|Matrix|string` Rows (or linear indices, then `cols` is the value).
/// @param cols `integer|integer[]|Matrix|string|number` Columns.
/// @param B `(Matrix|number|number[]|number[][])?` Values.
/// @code{.lua}
/// A:setsub(1, ':', 0)                  -- clear the first row
/// A:setsub({1, 2}, {1, 2}, mat.eye(2)) -- top-left block
/// @endcode
fn setsub(
    _: &Lua,
    (mut a, rows, cols, b): (UserDataRefMut<Matrix>, Value, Value, Value),
) -> mlua::Result<()> {
    let name = "mat.setsub";
    let a = &mut a.0;
    let (targets, shape, b) = if b.is_nil() {
        let k = selection(name, "", &rows, a, a.nrows() * a.ncols())?;
        let targets: Vec<(usize, usize)> = k.iter().map(|&k| split(a, k)).collect();
        let shape = (targets.len(), 1);
        (targets, shape, cols)
    } else {
        let r = selection(name, "row ", &rows, a, a.nrows())?;
        let c = selection(name, "column ", &cols, a, a.ncols())?;
        let shape = (r.len(), c.len());
        let targets = c
            .iter()
            .flat_map(|&j| r.iter().map(move |&i| (i, j)))
            .collect();
        (targets, shape, b)
    };
    let b = to_mat(&b).map_err(|e| error(name, e))?;
    let values = elements(&b);
    let linear = shape.1 == 1 && values.len() == targets.len();
    if values.len() == 1 {
        for &t in &targets {
            a[t] = values[0];
        }
    } else if (b.nrows(), b.ncols()) == shape || linear {
        for (&t, &x) in targets.iter().zip(&values) {
            a[t] = x;
        }
    } else {
        return Err(error(
            name,
            format!(
                "cannot assign {} to a {}x{} selection",
                size(&b),
                shape.0,
                shape.1
            ),
        ));
    }
    Ok(())
}

/// @brief Number of rows and columns; with `dim`, just that one.
///
/// @lua mat.size(A, dim)
/// @lua A:size(dim)
/// @param A `Matrix|number|number[]|number[][]` Input.
/// @param dim `integer?` 1 for rows, 2 for columns.
/// @return `integer` Rows (or the size along `dim`).
/// @return `integer?` Columns.
fn size_of(_: &Lua, (a, dim): (Arg, Option<f64>)) -> mlua::Result<(usize, Option<usize>)> {
    let a = a.0;
    match dim {
        None => Ok((a.nrows(), Some(a.ncols()))),
        Some(1.0) => Ok((a.nrows(), None)),
        Some(2.0) => Ok((a.ncols(), None)),
        Some(d) => Err(error("mat.size", format!("dim must be 1 or 2, got {d}"))),
    }
}

/// @brief Number of rows, MATLAB's `end` in the first index.
///
/// @lua A:rows()
/// @lua mat.rows(A)
/// @param A `Matrix` The matrix.
/// @return `integer`
fn rows(_: &Lua, a: UserDataRef<Matrix>) -> mlua::Result<usize> {
    Ok(a.0.nrows())
}

/// @brief Number of columns, MATLAB's `end` in the second index.
///
/// @lua A:cols()
/// @lua mat.cols(A)
/// @param A `Matrix` The matrix.
/// @return `integer`
fn cols(_: &Lua, a: UserDataRef<Matrix>) -> mlua::Result<usize> {
    Ok(a.0.ncols())
}

/// @brief Number of elements, also `#A`.
///
/// @lua mat.numel(A)
/// @lua A:numel()
/// @param A `Matrix|number|number[]|number[][]` Input.
/// @return `integer`
fn numel(_: &Lua, a: Arg) -> mlua::Result<usize> {
    Ok(a.0.nrows() * a.0.ncols())
}

/// @brief The larger dimension, or 0 when empty.
///
/// @lua mat.length(A)
/// @lua A:length()
/// @param A `Matrix|number|number[]|number[][]` Input.
/// @return `integer`
fn length(_: &Lua, a: Arg) -> mlua::Result<usize> {
    let a = a.0;
    Ok(if a.nrows() == 0 || a.ncols() == 0 {
        0
    } else {
        a.nrows().max(a.ncols())
    })
}

/// @brief Whether the matrix has no elements.
///
/// @lua mat.isempty(A)
/// @lua A:isempty()
/// @param A `Matrix|number|number[]|number[][]` Input.
/// @return `boolean`
fn isempty(_: &Lua, a: Arg) -> mlua::Result<bool> {
    Ok(a.0.nrows() == 0 || a.0.ncols() == 0)
}

/// @brief The transpose; `A.T` is the same.
///
/// @lua mat.transpose(A)
/// @lua A:transpose()
/// @lua A:t()
/// @param A `Matrix|number|number[]|number[][]` Input.
/// @return `Matrix`
fn transpose(_: &Lua, a: Arg) -> mlua::Result<Matrix> {
    Ok(Matrix(a.0.transpose().to_owned()))
}

/// @brief Whether two matrices have the same size and elements within `tol`.
///
/// @lua mat.equals(A, B, tol)
/// @lua A:equals(B, tol)
/// @param A `Matrix|number|number[]|number[][]` Left operand.
/// @param B `Matrix|number|number[]|number[][]` Right operand.
/// @param tol `number?` Largest allowed absolute difference, 0 by default.
/// @return `boolean`
fn equals(_: &Lua, (a, b, tol): (Arg, Arg, Option<f64>)) -> mlua::Result<bool> {
    let (a, b) = (a.0, b.0);
    let tol = tol.unwrap_or(0.0);
    Ok(a.nrows() == b.nrows()
        && a.ncols() == b.ncols()
        && elements(&a)
            .iter()
            .zip(elements(&b))
            .all(|(x, y)| x == &y || (x - y).abs() <= tol))
}

/// @brief The rows as nested Lua tables, `{ { a11, a12 }, { a21, a22 } }`.
///
/// @lua mat.totable(A)
/// @lua A:totable()
/// @param A `Matrix|number|number[]|number[][]` Input.
/// @return `number[][]`
fn totable(lua: &Lua, a: Arg) -> mlua::Result<Table> {
    let a = a.0;
    lua.create_sequence_from(
        (0..a.nrows())
            .map(|i| lua.create_sequence_from((0..a.ncols()).map(|j| a[(i, j)])))
            .collect::<mlua::Result<Vec<_>>>()?,
    )
}

/// @brief The elements of a vector as a flat Lua list.
///
/// @lua mat.tolist(v)
/// @lua A:tolist()
/// @param v `Matrix|number|number[]|number[][]` A row or column vector.
/// @return `number[]`
fn tolist(lua: &Lua, v: Arg) -> mlua::Result<Table> {
    let v = v.0;
    if !is_vector(&v) && v.nrows() * v.ncols() > 0 {
        return Err(error(
            "mat.tolist",
            format!("expected a vector, got {}", size(&v)),
        ));
    }
    lua.create_sequence_from(elements(&v))
}

/// @brief The rows one after another as a flat list `{ x1, y1, x2, y2, ... }`.
///
/// The inverse of `mat.fromPoints`; an `n x 2` matrix of UV points feeds
/// `pl:stroke` directly.
///
/// @lua mat.points(A)
/// @lua A:points()
/// @param A `Matrix|number|number[]|number[][]` One point per row.
/// @return `number[]`
/// @code{.lua}
/// local t = mat.linspace(0, 2 * math.pi, 64).T
/// local uv = mat.hcat(0.5 + 0.2 * mat.cos(t), 0.5 + 0.2 * mat.sin(t))
/// pl:stroke(uv:points())
/// @endcode
fn points(lua: &Lua, a: Arg) -> mlua::Result<Table> {
    let a = a.0;
    lua.create_sequence_from(
        (0..a.nrows())
            .flat_map(|i| (0..a.ncols()).map(move |j| (i, j)))
            .map(|at| a[at]),
    )
}

/// `A[k]`, `A.T` and methods.
///
/// @luafield A.T `Matrix` The transpose, like `A:t()`.
pub(super) fn meta_index(lua: &Lua, (ud, key): (AnyUserData, Value)) -> mlua::Result<Value> {
    if let Some(k) = as_number(&key) {
        let a = ud.borrow::<Matrix>()?;
        return read("Matrix", &a.0, k, None).map(Value::Number);
    }
    if let Value::String(s) = &key
        && s.as_bytes().as_ref() == b"T"
    {
        let t = ud.borrow::<Matrix>()?.0.transpose().to_owned();
        return lua.create_userdata(Matrix(t)).map(Value::UserData);
    }
    let methods: Table = lua.named_registry_value(METHODS)?;
    methods.raw_get(key)
}

/// `A[k] = x`.
pub(super) fn meta_new_index(
    _: &Lua,
    (ud, key, x): (AnyUserData, Value, Value),
) -> mlua::Result<()> {
    let (Some(k), Some(x)) = (as_number(&key), as_number(&x)) else {
        return Err(error(
            "Matrix",
            "only numeric elements can be assigned, as A[k] = x",
        ));
    };
    let mut a = ud.borrow_mut::<Matrix>()?;
    let a = &mut a.0;
    let k = one_index("Matrix", "", k, a, a.nrows() * a.ncols())?;
    let at = split(a, k);
    a[at] = x;
    Ok(())
}

/// `A(i, j)` reads an element; `A(rows, cols)` with lists or `':'` slices.
pub(super) fn meta_call(lua: &Lua, args: MultiValue) -> mlua::Result<Value> {
    let mut args = args.into_iter();
    let Some(Value::UserData(ud)) = args.next() else {
        return Err(error("Matrix", "called without a matrix"));
    };
    let a = ud.borrow::<Matrix>()?;
    let first = args.next().unwrap_or(Value::Nil);
    let second = args.next().unwrap_or(Value::Nil);
    match (as_number(&first), &second) {
        (Some(i), Value::Nil) => read("Matrix", &a.0, i, None).map(Value::Number),
        (Some(i), second) if as_number(second).is_some() => {
            read("Matrix", &a.0, i, as_number(second)).map(Value::Number)
        }
        _ => {
            let cols = (!second.is_nil()).then_some(&second);
            let m = slice("Matrix", &a.0, &first, cols)?;
            lua.create_userdata(Matrix(m)).map(Value::UserData)
        }
    }
}

pub(super) fn register(lua: &Lua, t: &Table) -> mlua::Result<()> {
    t.raw_set("get", function(lua, "mat.get", get)?)?;
    t.raw_set("set", function(lua, "mat.set", set)?)?;
    t.raw_set("row", function(lua, "mat.row", row)?)?;
    t.raw_set("col", function(lua, "mat.col", col)?)?;
    t.raw_set("sub", function(lua, "mat.sub", sub)?)?;
    t.raw_set("setsub", function(lua, "mat.setsub", setsub)?)?;
    t.raw_set("size", function(lua, "mat.size", size_of)?)?;
    t.raw_set("rows", function(lua, "mat.rows", rows)?)?;
    t.raw_set("cols", function(lua, "mat.cols", cols)?)?;
    t.raw_set("numel", function(lua, "mat.numel", numel)?)?;
    t.raw_set("length", function(lua, "mat.length", length)?)?;
    t.raw_set("isempty", function(lua, "mat.isempty", isempty)?)?;
    t.raw_set("transpose", function(lua, "mat.transpose", transpose)?)?;
    t.raw_set("t", function(lua, "mat.transpose", transpose)?)?;
    t.raw_set("equals", function(lua, "mat.equals", equals)?)?;
    t.raw_set("totable", function(lua, "mat.totable", totable)?)?;
    t.raw_set("tolist", function(lua, "mat.tolist", tolist)?)?;
    t.raw_set("points", function(lua, "mat.points", points)?)?;
    Ok(())
}
