//! @luamodule Config
//!
//! The table passed to `pipeline.conf`. Every field has a default, so a
//! script only sets what it changes.

/// Script configuration, read back after `pipeline.conf`.
pub(crate) struct Config {
    /// @luafield t.title `string` Title shown in the playground.
    /// Defaults to `'Untitled'`.
    pub title: String,
    /// @brief Timeline settings.
    /// @lua t.timeline
    /// @type `table`
    pub timeline: Timeline,
    /// @brief Default tessellation of `pass:surface`.
    /// @lua t.surface
    /// @type `table`
    pub surface: Surface,
}

pub(crate) struct Timeline {
    /// @luafield t.timeline.duration `number` Length in seconds. Defaults to 10.
    pub duration: f64,
    /// @luafield t.timeline.fps `integer` Frames per second used to sample the
    /// timeline. Defaults to 30.
    pub fps: u32,
    /// @luafield t.timeline.loop `boolean` Whether playback wraps around.
    /// Defaults to `true`.
    pub looping: bool,
}

pub(crate) struct Surface {
    /// Grid size `{ nu, nv }`. Defaults to `{ 64, 32 }`.
    ///
    /// @lua t.surface.segments
    /// @type `integer[]`
    pub segments: [u32; 2],
}
