//! @luamodule pipeline.fs
//!
//! Read-only access to the files uploaded to the project. Paths are
//! relative and `/`-separated; a leading `./` or `/` is ignored and `..` is
//! rejected.
//!
//! `require 'a.b'` loads the module `a/b.lua`, or `a/b/init.lua`, from the
//! same files and returns its value (`true` when it returns nothing). Each
//! module runs once per script load; errors in it name its file and line.
//! Modules not found in the project come from the built-in library:
//! `require 'manim'` loads manim-lite, a port of the manim animation library.
//!
//! ```lua
//! local gear = require 'shapes.gear'   -- shapes/gear.lua
//! ```

use std::cell::RefCell;
use std::collections::HashSet;
use std::rc::Rc;

use mlua::chunk::ChunkMode;
use mlua::{Lua, LuaString, Table, Value};

use super::{Shared, builtin, shared_function};

pub(super) fn create(lua: &Lua, shared: &Rc<Shared>) -> mlua::Result<Table> {
    let fs = lua.create_table()?;
    fs.set(
        "read",
        shared_function(lua, shared, "pipeline.fs.read", read)?,
    )?;
    fs.set(
        "exists",
        shared_function(lua, shared, "pipeline.fs.exists", exists)?,
    )?;
    fs.set(
        "list",
        shared_function(lua, shared, "pipeline.fs.list", list)?,
    )?;
    Ok(fs)
}

/// @brief Reads a project file.
///
/// Raises an error naming the path when the file does not exist.
///
/// @lua pipeline.fs.read(path)
/// @param path `string` Path of the file, such as `'data/profile.csv'`.
/// @return `string` The file's contents (bytes, not necessarily text).
/// @code{.lua}
/// for x, y in pipeline.fs.read('data/profile.csv'):gmatch('([^,\n]+),([^,\n]+)') do
///   print(tonumber(x), tonumber(y))
/// end
/// @endcode
fn read(lua: &Lua, shared: &Rc<Shared>, path: String) -> mlua::Result<LuaString> {
    match shared.files.get(&path) {
        Some(data) => lua.create_string(data),
        None => Err(mlua::Error::runtime(format!(
            "no file '{path}' in the project"
        ))),
    }
}

/// @brief Whether a project file exists.
///
/// @lua pipeline.fs.exists(path)
/// @param path `string` Path of the file.
/// @return `boolean` `true` when the file exists.
fn exists(_: &Lua, shared: &Rc<Shared>, path: String) -> mlua::Result<bool> {
    Ok(shared.files.get(&path).is_some())
}

/// @brief Lists the project files under a folder.
///
/// @lua pipeline.fs.list(dir)
/// @param dir? `string` Folder to list, recursively; every file when omitted.
/// @return `string[]` Sorted file paths.
/// @code{.lua}
/// for _, path in ipairs(pipeline.fs.list('data')) do print(path) end
/// @endcode
fn list(_: &Lua, shared: &Rc<Shared>, dir: Option<String>) -> mlua::Result<Vec<String>> {
    let paths = shared
        .files
        .list(dir.as_deref().unwrap_or(""))
        .map_err(mlua::Error::runtime)?;
    Ok(paths.into_iter().map(str::to_owned).collect())
}

/// Installs the global `require`, which loads Lua modules from the project
/// files and caches them for the lifetime of the state.
pub(super) fn install_require(lua: &Lua, shared: &Rc<Shared>) -> mlua::Result<()> {
    let loaded = lua.create_table()?;
    let loading = Rc::new(RefCell::new(HashSet::new()));
    let shared = Rc::clone(shared);
    let require = lua
        .create_function(move |lua, name: String| require(lua, &shared, &loaded, &loading, name))?;
    lua.globals().raw_set("require", require)
}

/// Lua's `require` over the project files, as the module docs describe it
/// (the reference has no section for globals). The module runs with its
/// name as argument; a module required while it is still loading fails.
fn require(
    lua: &Lua,
    shared: &Shared,
    loaded: &Table,
    loading: &RefCell<HashSet<String>>,
    name: String,
) -> mlua::Result<Value> {
    let cached: Value = loaded.raw_get(name.as_str())?;
    if !cached.is_nil() {
        return Ok(cached);
    }
    if loading.borrow().contains(&name) {
        return Err(mlua::Error::runtime(format!(
            "loop or previous error loading module '{name}'"
        )));
    }
    let base = name.replace('.', "/");
    let candidates = [format!("{base}.lua"), format!("{base}/init.lua")];
    // Project files come first, so a project can carry its own copy of a
    // built-in module.
    let found = candidates
        .iter()
        .find_map(|path| {
            let source = shared.files.get(path)?;
            Some((crate::files::normalize(path).unwrap_or_default(), source))
        })
        .or_else(|| {
            let (path, source) = builtin::module(&name)?;
            Some((format!("<builtin>/{path}"), source.as_bytes()))
        });
    let Some((path, source)) = found else {
        return Err(mlua::Error::runtime(format!(
            "module '{name}' not found:\n\tno file '{}'\n\tno file '{}'",
            candidates[0], candidates[1]
        )));
    };
    let chunk = lua
        .load(source)
        .set_name(format!("@{path}"))
        .set_mode(ChunkMode::Text)
        .into_function()?;
    loading.borrow_mut().insert(name.clone());
    let result = chunk.call::<Value>(name.as_str());
    loading.borrow_mut().remove(&name);
    let value = match result? {
        Value::Nil => Value::Boolean(true),
        value => value,
    };
    loaded.raw_set(name, &value)?;
    Ok(value)
}

#[cfg(test)]
mod tests;
