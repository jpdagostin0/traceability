//! @luamodule pipeline.timeline
//!
//! The timeline is random access: any time can be evaluated directly.

use mlua::{Lua, Table};

pub(crate) fn register(lua: &Lua, timeline: &Table) -> mlua::Result<()> {
    /// @lua pipeline.timeline.getTime()
    /// @return `number` Current time in seconds.
    timeline.set("getTime", lua.create_function(|_, ()| Ok(0.0))?)?;

    /// \brief Returns the timeline length.
    /// \lua pipeline.timeline.getDuration()
    /// \return `number` Length in seconds.
    timeline.set("getDuration", lua.create_function(|_, ()| Ok(10.0))?)?;

    /// @brief How far through the timeline the current time is.
    /// @lua pipeline.timeline.getProgress()
    /// @returns `number` `time / duration`, from 0 to 1.
    timeline.set("getProgress", lua.create_function(|_, ()| Ok(0.0))?)?;

    /// @brief Declares a keyframed track.
    ///
    /// Easing names describe how a keyframe is approached from the previous
    /// one: `'linear'` (default), `'step'`, `'smooth'`, `'in'`, `'out'`.
    /// Before the first and after the last keyframe the track holds its end
    /// value.
    ///
    /// @lua pipeline.timeline.track(name, keyframes, opts)
    /// @param name `string` Unique track name, also used by `\ptrack{name}`.
    /// @param keyframes `{ [1]: number, [2]: number, [3]: string? }[]` List of
    ///   `{ time, value, easing }`.
    /// @param opts `{ unit: string? }?` Display options; `opts.unit` is shown
    ///   next to values.
    /// @return `Track` The new track.
    /// @code{.lua}
    /// volume = pipeline.timeline.track('volume', {
    ///   { 0, 1.5 }, { 4, 4.0, 'smooth' }, { 8, 1.5, 'smooth' },
    /// }, { unit = 'u³' })
    /// @endcode
    /// Read it back while drawing:
    /// @code{.lua}
    /// local v = volume:get()
    /// @endcode
    timeline.set("track", lua.create_function(track)?)?;

    /// @brief Value of a track by name.
    /// @lua pipeline.timeline.get(name, time)
    /// @param name `string` Track name.
    /// @param time `number?` Defaults to the current time.
    /// @return `number`
    timeline.set("get", lua.create_function(get)?)?;
    Ok(())
}

fn track(_: &Lua, _: (String, Table, Option<Table>)) -> mlua::Result<()> {
    Ok(())
}

fn get(_: &Lua, _: (String, Option<f64>)) -> mlua::Result<f64> {
    Ok(0.0)
}
