//! Calls into the script's callbacks.

use mlua::{Function, Lua, Table};

/// @brief Fills in the configuration.
///
/// Called once, before anything else.
///
/// @lua function pipeline.conf(t)
/// @param t `Config` The configuration table, pre-filled with defaults.
/// @code{.lua}
/// function pipeline.conf(t)
///   t.title = 'Breathing torus'
///   t.timeline.duration = 8
/// end
/// @endcode
pub(crate) fn conf(lua: &Lua, config: Table) -> mlua::Result<()> {
    call(lua, "conf", config)
}

/// Called once, after `conf`. Declare tracks and precompute here.
///
/// @callback
/// @lua pipeline.load()
pub(crate) fn load(lua: &Lua) -> mlua::Result<()> {
    call(lua, "load", ())
}

/// @brief Advances the scene.
///
/// Called before each `draw`. Frames are evaluated in any order, so this
/// must depend only on `time`, not on how many times it ran.
///
/// @lua function pipeline.update(time)
/// @param time `number` Seconds from the start of
///   the timeline.
pub(crate) fn update(lua: &Lua, time: f64) -> mlua::Result<()> {
    call(lua, "update", time)
}

/// @brief Builds the scene for the current time.
///
/// Called once per evaluated frame. Required.
///
/// @lua function pipeline.draw(pass)
/// @param pass `Pass` Collects the surfaces and labels of this frame.
/// @code{.lua}
/// function pipeline.draw(pass)
///   pass:sphere(0, 0, 0, 1)
/// end
/// @endcode
pub(crate) fn draw(lua: &Lua, pass: Table) -> mlua::Result<()> {
    call(lua, "draw", pass)
}

fn call(lua: &Lua, name: &str, args: impl mlua::IntoLuaMulti) -> mlua::Result<()> {
    let pipeline: Table = lua.globals().get("pipeline")?;
    match pipeline.get::<Option<Function>>(name)? {
        Some(f) => f.call(args),
        None => Ok(()),
    }
}
