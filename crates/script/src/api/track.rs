//! @luamodule Track
//!
//! A keyframed value returned by `pipeline.timeline.track`.

use std::rc::Rc;

use mlua::{Lua, MetaMethod, UserData, UserDataMethods};

use super::Shared;
use crate::timeline::Track;

/// The userdata scripts hold for a declared track.
pub(super) struct TrackHandle {
    pub track: Rc<Track>,
    pub shared: Rc<Shared>,
}

impl UserData for TrackHandle {
    fn add_methods<M: UserDataMethods<Self>>(methods: &mut M) {
        methods.add_method("get", get);
        methods.add_method("getName", get_name);
        methods.add_meta_method(MetaMethod::ToString, |_, this, ()| {
            Ok(format!("Track({})", this.track.name))
        });
    }
}

/// @brief Value of the track.
///
/// @lua track:get(time)
/// @param time `number?` Seconds; defaults to the current time.
/// @return `number` The interpolated value.
/// @code{.lua}
/// local r = math.sqrt(volume:get() / (2 * math.pi ^ 2 * R))
/// @endcode
fn get(_: &Lua, this: &TrackHandle, time: Option<f64>) -> mlua::Result<f64> {
    Ok(this
        .track
        .value(time.unwrap_or_else(|| this.shared.time.get())))
}

/// @brief Name the track was declared with.
///
/// @lua track:getName()
/// @return `string` The name.
fn get_name(_: &Lua, this: &TrackHandle, _: ()) -> mlua::Result<String> {
    Ok(this.track.name.clone())
}
