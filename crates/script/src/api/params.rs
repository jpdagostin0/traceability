//! `pipeline.params`: the values of the scene parameters.

use mlua::{Lua, Table};

use crate::config::{Param, ParamValue};

/// @brief Values of the scene parameters declared in `t.params`, by name.
///
/// Numbers for sliders, booleans for checkboxes and strings for choices.
/// Empty while the chunk runs, the defaults from `pipeline.load` on, and the
/// values set on the page in `pipeline.update`, `pipeline.draw` and
/// `pipeline.annotate`: read them there, every frame, since moving a slider
/// evaluates the frame again without loading the script.
///
/// @lua pipeline.params
/// @return `table<string, any>` One entry per parameter: a number, boolean or string.
/// @code{.lua}
/// function pipeline.conf(t)
///   t.params = { { 'r', label = 'Radius', min = 0.5, max = 2, default = 1 } }
/// end
///
/// function pipeline.draw(pl)
///   pl:sphere(0, 0, 0, pipeline.params.r)
/// end
/// @endcode
pub(super) fn create(lua: &Lua) -> mlua::Result<Table> {
    lua.create_table()
}

/// Puts `values` (one per declared parameter, in order) into `table`.
pub(crate) fn assign(table: &Table, params: &[Param], values: &[ParamValue]) -> mlua::Result<()> {
    for (param, value) in params.iter().zip(values) {
        table.raw_set(param.name.as_str(), value)?;
    }
    Ok(())
}
