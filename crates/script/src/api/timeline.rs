//! @luamodule pipeline.timeline
//!
//! Time and keyframed tracks. Frames are evaluated in any order, so read the
//! time from here rather than counting frames.

use std::rc::Rc;

use mlua::{AnyUserData, Lua, Table, Value};

use super::track::TrackHandle;
use super::{Shared, shared_function};
use crate::config::as_number;
use crate::timeline::{Easing, Keyframe, Track};

pub(super) fn create(lua: &Lua, shared: &Rc<Shared>) -> mlua::Result<Table> {
    let timeline = lua.create_table()?;
    timeline.set(
        "getTime",
        shared_function(lua, shared, "pipeline.timeline.getTime", get_time)?,
    )?;
    timeline.set(
        "getDuration",
        shared_function(lua, shared, "pipeline.timeline.getDuration", get_duration)?,
    )?;
    timeline.set(
        "getProgress",
        shared_function(lua, shared, "pipeline.timeline.getProgress", get_progress)?,
    )?;
    timeline.set(
        "track",
        shared_function(lua, shared, "pipeline.timeline.track", track)?,
    )?;
    timeline.set(
        "get",
        shared_function(lua, shared, "pipeline.timeline.get", get)?,
    )?;
    Ok(timeline)
}

/// @brief Time of the frame being evaluated.
///
/// 0 while `pipeline.conf` and `pipeline.load` run.
///
/// @lua pipeline.timeline.getTime()
/// @return `number` Seconds from the start of the timeline.
fn get_time(_: &Lua, shared: &Rc<Shared>, _: ()) -> mlua::Result<f64> {
    Ok(shared.time.get())
}

/// @brief Length of the timeline.
///
/// @lua pipeline.timeline.getDuration()
/// @return `number` Seconds, as set by `t.timeline.duration` in `pipeline.conf`.
fn get_duration(_: &Lua, shared: &Rc<Shared>, _: ()) -> mlua::Result<f64> {
    Ok(shared.duration.get())
}

/// @brief How far through the timeline the current frame is.
///
/// @lua pipeline.timeline.getProgress()
/// @return `number` `time / duration`, clamped to `[0, 1]`.
/// @code{.lua}
/// local angle = 2 * math.pi * pipeline.timeline.getProgress()
/// @endcode
fn get_progress(_: &Lua, shared: &Rc<Shared>, _: ()) -> mlua::Result<f64> {
    let duration = shared.duration.get();
    Ok(if duration > 0.0 {
        (shared.time.get() / duration).clamp(0.0, 1.0)
    } else {
        0.0
    })
}

/// @brief Declares a keyframed track.
///
/// Each keyframe is `{ time, value, easing }`; the easing says how the
/// keyframe is approached from the previous one: `'linear'` (default),
/// `'step'`, `'smooth'`, `'in'` or `'out'`. Before the first and after the
/// last keyframe the track holds its end value. Declaring a track again
/// under the same name replaces it.
///
/// Tracks declared in `pipeline.load` are listed by the playground, which
/// shows their values next to the timeline and in the document.
///
/// @lua pipeline.timeline.track(name, keyframes, opts)
/// @param name `string` Unique name of the track.
/// @param keyframes `table` List of `{ time, value, easing? }`, in any order.
/// @param opts `table?` `unit`: a display string such as `'u³'`.
/// @return `Track` The declared track.
/// @code{.lua}
/// function pipeline.load()
///   volume = pipeline.timeline.track('volume', {
///     { 0, 1.5 }, { 4, 4.0, 'smooth' }, { 8, 1.5, 'smooth' },
///   }, { unit = 'u³' })
/// end
/// @endcode
fn track(
    lua: &Lua,
    shared: &Rc<Shared>,
    (name, keys, opts): (String, Table, Option<Table>),
) -> mlua::Result<AnyUserData> {
    let error =
        |message: String| mlua::Error::runtime(format!("pipeline.timeline.track: {message}"));
    let mut keyframes = Vec::with_capacity(keys.raw_len());
    for (i, key) in keys.sequence_values::<Value>().enumerate() {
        let Value::Table(key) = key? else {
            return Err(error(format!(
                "keyframe {} must be a table {{ time, value, easing }}",
                i + 1
            )));
        };
        let number = |index: usize, field: &str| -> mlua::Result<Option<f64>> {
            let value = match key.raw_get::<Value>(index)? {
                Value::Nil => key.raw_get::<Value>(field)?,
                value => value,
            };
            Ok(as_number(&value).filter(|n| n.is_finite()))
        };
        let (Some(time), Some(value)) = (number(1, "time")?, number(2, "value")?) else {
            return Err(error(format!(
                "keyframe {} needs a numeric time and value",
                i + 1
            )));
        };
        let easing = match key.raw_get::<Value>(3)? {
            Value::Nil => key.raw_get::<Value>("easing")?,
            value => value,
        };
        let easing = match easing {
            Value::Nil => Easing::Linear,
            Value::String(s) => Easing::from_name(&s.to_str()?).ok_or_else(|| {
                let names: Vec<_> = Easing::NAMES
                    .iter()
                    .map(|(n, _)| format!("'{n}'"))
                    .collect();
                error(format!(
                    "keyframe {} has unknown easing '{}' (use {})",
                    i + 1,
                    s.display(),
                    names.join(", ")
                ))
            })?,
            other => {
                return Err(error(format!(
                    "keyframe {} easing must be a string, got {}",
                    i + 1,
                    other.type_name()
                )));
            }
        };
        keyframes.push(Keyframe {
            time,
            value,
            easing,
        });
    }
    let unit = match opts {
        Some(opts) => match opts.get::<Value>("unit")? {
            Value::Nil => String::new(),
            Value::String(s) => s.to_str()?.to_owned(),
            other => {
                return Err(error(format!(
                    "opts.unit must be a string, got {}",
                    other.type_name()
                )));
            }
        },
        None => String::new(),
    };
    let track = Track::new(name, unit, keyframes)
        .ok_or_else(|| error("a track needs at least one keyframe".to_owned()))?;
    let track = Rc::new(track);
    {
        let mut tracks = shared
            .tracks
            .try_borrow_mut()
            .map_err(mlua::Error::external)?;
        match tracks.iter_mut().find(|t| t.name == track.name) {
            Some(existing) => *existing = Rc::clone(&track),
            None => tracks.push(Rc::clone(&track)),
        }
    }
    lua.create_userdata(TrackHandle {
        track,
        shared: Rc::clone(shared),
    })
}

/// @brief Value of a track by name.
///
/// @lua pipeline.timeline.get(name, time)
/// @param name `string` Name the track was declared with.
/// @param time `number?` Seconds; defaults to the current time.
/// @return `number` The track's value at `time`.
/// @code{.lua}
/// local v = pipeline.timeline.get('volume')
/// @endcode
fn get(
    _: &Lua,
    shared: &Rc<Shared>,
    (name, time): (mlua::LuaString, Option<f64>),
) -> mlua::Result<f64> {
    let time = time.unwrap_or_else(|| shared.time.get());
    let tracks = shared.tracks.try_borrow().map_err(mlua::Error::external)?;
    let name = name.as_bytes();
    tracks
        .iter()
        .find(|t| t.name.as_bytes() == &*name)
        .map(|t| t.value(time))
        .ok_or_else(|| {
            mlua::Error::runtime(format!(
                "pipeline.timeline.get: no track named '{}'",
                String::from_utf8_lossy(&name)
            ))
        })
}
