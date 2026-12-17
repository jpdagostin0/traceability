//! @luamodule mat
//!
//! Dense real matrices and linear algebra with MATLAB semantics, backed by
//! faer: 1-based indices, column vectors from plain lists, scalars that
//! broadcast, dimension 1 (down the columns) as the default for reductions,
//! and sizes in error messages. See `Matrix` for the operators and methods.
//!
//! Construct with `mat{{1, 2}, {3, 4}}` (or `mat.new`), `mat.zeros`,
//! `mat.eye`, `mat.linspace`, `mat.range` (MATLAB's `a:step:b`) and the
//! other constructors. Every function that takes a matrix also takes a
//! number or a table of rows. Reductions of a vector, and other 1x1
//! results, come back as plain numbers.
//!
//! `mat.globals()` adds the functions as globals for plain MATLAB style:
//! `local A = magic(4); print(inv(A) * A)`.
//!
//! @luaoperator call(number[]|number[][]|Matrix|number): Matrix

mod arith;
mod build;
mod format;
mod index;
mod linalg;
mod matrix;
mod reduce;
mod util;

use mlua::{Lua, MultiValue, Table, Value};

pub(crate) use matrix::to_mat;

/// Module functions that do not take a matrix first, so are not methods.
const NOT_METHODS: &[&str] = &[
    "new",
    "zeros",
    "ones",
    "eye",
    "rand",
    "randn",
    "seed",
    "linspace",
    "range",
    "colon",
    "meshgrid",
    "magic",
    "fromPoints",
    "globals",
    "horzcat",
    "vertcat",
    "atan2",
    "interp1",
    "polyfit",
    "polyval",
    "roots",
    "trapz",
    "cumtrapz",
];

/// Creates the `mat` module and the method table of `Matrix`.
pub(super) fn create(lua: &Lua) -> mlua::Result<Table> {
    let mat = lua.create_table()?;
    build::register(lua, &mat)?;
    index::register(lua, &mat)?;
    arith::add_binary(lua, &mat)?;
    arith::add_unary(lua, &mat)?;
    reduce::register(lua, &mat)?;
    linalg::register(lua, &mat)?;
    util::register(lua, &mat)?;

    let methods = lua.create_table()?;
    for pair in mat.pairs::<Value, Value>() {
        let (name, f) = pair?;
        let skip = matches!(&name, Value::String(s) if NOT_METHODS.iter().any(|n| s.as_bytes().as_ref() == n.as_bytes()));
        if !skip {
            methods.raw_set(name, f)?;
        }
    }
    lua.set_named_registry_value(matrix::METHODS, methods)?;

    mat.raw_set("globals", lua.create_function(globals)?)?;
    let meta = lua.create_table()?;
    let new: mlua::Function = mat.raw_get("new")?;
    meta.raw_set(
        "__call",
        lua.create_function(move |_, args: MultiValue| {
            // Skip the module itself.
            new.call::<Value>(args.into_iter().skip(1).collect::<MultiValue>())
        })?,
    )?;
    mat.set_metatable(Some(meta))?;
    Ok(mat)
}

/// @brief Adds the `mat` functions as globals, for MATLAB-style scripts.
///
/// Existing globals are kept, so Lua's own functions win. Off by default.
///
/// @lua mat.globals()
/// @code{.lua}
/// mat.globals()
/// local A = magic(4)
/// print(det(A), rank(A))
/// @endcode
fn globals(lua: &Lua, _: ()) -> mlua::Result<()> {
    let globals = lua.globals();
    let mat: Table = globals.raw_get("mat")?;
    for pair in mat.pairs::<Value, Value>() {
        let (name, f) = pair?;
        if globals.raw_get::<Value>(name.clone())?.is_nil() {
            globals.raw_set(name, f)?;
        }
    }
    Ok(())
}

#[cfg(test)]
mod tests;
