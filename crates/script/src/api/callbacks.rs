//! @luamodule pipeline
//!
//! The global table a script talks to the pipeline through. Define the
//! callbacks below on it; only `pipeline.draw` is required.

use mlua::{AnyUserData, Function, Table, Value};

/// The callback `name` of `pipeline`, if the script defined it.
fn callback(pipeline: &Table, name: &str) -> mlua::Result<Option<Function>> {
    match pipeline.get::<Value>(name)? {
        Value::Nil => Ok(None),
        Value::Function(f) => Ok(Some(f)),
        other => Err(mlua::Error::runtime(format!(
            "pipeline.{name} must be a function, got {}",
            other.type_name()
        ))),
    }
}

/// @brief Configures the script before anything else runs.
///
/// Called once, right after the script is loaded. `t` arrives filled with
/// defaults; change the fields you need.
///
/// @lua pipeline.conf(t)
/// @param t `Config` The configuration table.
/// @code{.lua}
/// function pipeline.conf(t)
///   t.title = 'Breathing torus'
///   t.timeline.duration = 8
///   t.surface.segments = { 96, 48 }
/// end
/// @endcode
pub(crate) fn conf(pipeline: &Table, t: &Table) -> mlua::Result<()> {
    match callback(pipeline, "conf")? {
        Some(f) => f.call(t),
        None => Ok(()),
    }
}

/// @brief Sets the scene up.
///
/// Called once, after `pipeline.conf`. Declare tracks and precompute
/// anything that does not depend on time here.
///
/// @lua pipeline.load()
/// @code{.lua}
/// function pipeline.load()
///   radius = pipeline.timeline.track('radius', { { 0, 1 }, { 5, 2, 'smooth' } })
/// end
/// @endcode
pub(crate) fn load(pipeline: &Table) -> mlua::Result<()> {
    match callback(pipeline, "load")? {
        Some(f) => f.call(()),
        None => Ok(()),
    }
}

/// @brief Advances the scene to a point on the timeline.
///
/// Called before every `pipeline.draw`. Frames are evaluated in any order
/// (the scrubber jumps, the timeline is sampled for the volume graph), so
/// compute everything from `time` rather than from previous calls.
///
/// @lua pipeline.update(time)
/// @param time `number` Seconds from the start of the timeline.
/// @code{.lua}
/// function pipeline.update(time)
///   angle = time * math.pi / 4
/// end
/// @endcode
pub(crate) fn update(pipeline: &Table, time: f64) -> mlua::Result<()> {
    match callback(pipeline, "update")? {
        Some(f) => f.call(time),
        None => Ok(()),
    }
}

/// @brief Builds the scene for the current time.
///
/// Called once per evaluated frame, after `pipeline.update`. Required.
///
/// @lua pipeline.draw(pass)
/// @param pass `Pass` Collects the surfaces and labels of this frame.
/// @code{.lua}
/// function pipeline.draw(pass)
///   pass:sphere(0, 0, 0, 1)
/// end
/// @endcode
pub(crate) fn draw(pipeline: &Table, pass: &AnyUserData) -> mlua::Result<()> {
    ensure_draw(pipeline)?.call(pass)
}

/// Fails unless the script defines `pipeline.draw` and `pipeline.update` is
/// a function if set.
pub(crate) fn check(pipeline: &Table) -> mlua::Result<()> {
    callback(pipeline, "update")?;
    ensure_draw(pipeline).map(drop)
}

fn ensure_draw(pipeline: &Table) -> mlua::Result<Function> {
    callback(pipeline, "draw")?.ok_or_else(|| mlua::Error::runtime("pipeline.draw is not defined"))
}
