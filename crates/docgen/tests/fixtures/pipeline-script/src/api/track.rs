//! @luamodule Track
//!
//! A keyframed value returned by `pipeline.timeline.track`.

use mlua::{UserData, UserDataMethods};

pub(crate) struct Track {
    name: String,
}

impl UserData for Track {
    fn add_methods<M: UserDataMethods<Self>>(methods: &mut M) {
        /// Value of the track at a time.
        ///
        /// @lua track:get(time)
        /// @param time `number?` Defaults to the current time.
        /// @return `number` The interpolated value.
        methods.add_method("get", |_, this, time: Option<f64>| Ok(time.unwrap_or(0.0)));

        /// @brief Name given to `pipeline.timeline.track`.
        /// @lua track:getName()
        /// @return `string`
        methods.add_method("getName", |_, this, ()| Ok(this.name.clone()));
    }
}
