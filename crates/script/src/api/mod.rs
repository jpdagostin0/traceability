//! The Lua API: the `pipeline` global and the objects scripts receive.

mod builtin;
mod callbacks;
mod fs;
mod mat;
mod math;
mod params;
mod pass;
mod sandbox;
mod text;
mod timeline;
mod track;

use std::cell::{Cell, RefCell};
use std::rc::Rc;

use mlua::{FromLuaMulti, Function, IntoLuaMulti, Lua, MultiValue, Table};

use crate::files::Files;
use crate::logs::Logs;
use crate::timeline::Track;

pub(crate) use callbacks::{annotate, check, conf, draw, load, update};
pub(crate) use params::assign as assign_params;
pub(crate) use pass::{Pass, auto_options};

/// State the Lua functions share with the runtime.
#[derive(Debug, Default)]
pub(crate) struct Shared {
    /// Time of the frame being evaluated, 0 while loading.
    pub time: Cell<f64>,
    /// Timeline length from the configuration.
    pub duration: Cell<f64>,
    /// Declared tracks in declaration order.
    pub tracks: RefCell<Vec<Rc<Track>>>,
    /// Where `print` writes.
    pub logs: Rc<RefCell<Logs>>,
    /// The project files `require` and `pipeline.fs` read.
    pub files: Rc<Files>,
}

/// Sandboxes the state and installs the `pipeline` global, which it returns.
pub(crate) fn install(lua: &Lua, shared: &Rc<Shared>) -> mlua::Result<Table> {
    sandbox::install(lua, shared)?;
    fs::install_require(lua, shared)?;
    let pipeline = lua.create_table()?;
    pipeline.set("timeline", timeline::create(lua, shared)?)?;
    pipeline.set("math", math::create(lua)?)?;
    pipeline.set("fs", fs::create(lua, shared)?)?;
    pipeline.set("text", text::create(lua)?)?;
    pipeline.set("params", params::create(lua)?)?;
    lua.globals().set("pipeline", &pipeline)?;
    lua.globals().set("mat", mat::create(lua)?)?;
    Ok(pipeline)
}

/// A Lua function backed by `f`; argument errors name it `name`.
fn function<A, R>(
    lua: &Lua,
    name: &'static str,
    f: fn(&Lua, A) -> mlua::Result<R>,
) -> mlua::Result<Function>
where
    A: FromLuaMulti + 'static,
    R: IntoLuaMulti + 'static,
{
    lua.create_function(move |lua, args: MultiValue| {
        f(lua, A::from_lua_args(args, 1, Some(name), lua)?)
    })
}

/// Like [`function`], for functions that read the shared state.
fn shared_function<A, R>(
    lua: &Lua,
    shared: &Rc<Shared>,
    name: &'static str,
    f: fn(&Lua, &Rc<Shared>, A) -> mlua::Result<R>,
) -> mlua::Result<Function>
where
    A: FromLuaMulti + 'static,
    R: IntoLuaMulti + 'static,
{
    let shared = Rc::clone(shared);
    lua.create_function(move |lua, args: MultiValue| {
        f(lua, &shared, A::from_lua_args(args, 1, Some(name), lua)?)
    })
}

#[cfg(test)]
mod tests;
