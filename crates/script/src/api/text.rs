//! @luamodule pipeline.text
//!
//! Text as `pl:text` draws it, for layouts computed before drawing.

use mlua::{Lua, Table};

use super::function;
use crate::drawing::text;

pub(super) fn create(lua: &Lua) -> mlua::Result<Table> {
    let t = lua.create_table()?;
    t.set("measure", function(lua, "pipeline.text.measure", measure)?)?;
    Ok(t)
}

/// @brief Measures text as `pl:text` draws it.
///
/// Returns the width and height of the text's bounding box for a `size`
/// em (0.5 by default), so layouts can be computed before drawing. Without
/// a TeX renderer (outside the browser) the size is estimated.
///
/// @lua pipeline.text.measure(text, size)
/// @param text `string` Text with inline TeX between dollar signs.
/// @param size `number?` One em in world units, as `pl:text`'s `size`.
/// @return `number` Width in world units.
/// @return `number` Height in world units.
/// @code{.lua}
/// local w, h = pipeline.text.measure('$e^{i\\pi} = -1$', 0.6)
/// @endcode
fn measure(_: &Lua, (content, size): (String, Option<f64>)) -> mlua::Result<(f64, f64)> {
    let size = size.unwrap_or(0.5);
    if !(size.is_finite() && size > 0.0) {
        return Err(mlua::Error::runtime(
            "pipeline.text.measure: size must be a positive number",
        ));
    }
    let shape = text::shape(&content);
    Ok((shape.width() * size, shape.height() * size))
}
