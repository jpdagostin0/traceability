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
///   t.description = 'A torus whose tube swells and shrinks.'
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
/// @lua pipeline.draw(pl)
/// @param pl `Pass` Collects the surfaces and labels of this frame.
/// @code{.lua}
/// function pipeline.draw(pl)
///   pl:sphere(0, 0, 0, 1)
/// end
/// @endcode
pub(crate) fn draw(pipeline: &Table, pass: &AnyUserData) -> mlua::Result<()> {
    ensure_draw(pipeline)?.call(pass)
}

/// @brief Annotates the frame, after `pipeline.draw`.
///
/// Optional. Called with the same `pl`, its transform and colour reset, so
/// UV and world positions here are absolute. The viewport writes strokes
/// and labels drawn on the model into this function, creating it at the end
/// of the script when missing; keep hand-written annotations here too so
/// they stay apart from the geometry.
///
/// @lua pipeline.annotate(pl)
/// @param pl `Pass` The pass `pipeline.draw` filled.
/// @code{.lua}
/// function pipeline.annotate(pl)
///   pl:label(0.25, 0.5, 'outer equator')
///   pl:stroke({ 0.1, 0.5, 0.2, 0.45 }, { color = 0xa6e22e, width = 8 })
/// end
/// @endcode
pub(crate) fn annotate(pipeline: &Table, pass: &AnyUserData) -> mlua::Result<()> {
    match callback(pipeline, "annotate")? {
        Some(f) => f.call(pass),
        None => Ok(()),
    }
}

/// Fails unless the script defines `pipeline.draw` and the other callbacks
/// it sets are functions.
pub(crate) fn check(pipeline: &Table) -> mlua::Result<()> {
    callback(pipeline, "update")?;
    callback(pipeline, "annotate")?;
    ensure_draw(pipeline).map(drop)
}

fn ensure_draw(pipeline: &Table) -> mlua::Result<Function> {
    callback(pipeline, "draw")?.ok_or_else(|| mlua::Error::runtime("pipeline.draw is not defined"))
}
