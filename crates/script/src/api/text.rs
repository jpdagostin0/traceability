//! @luamodule pipeline.text
//!
//! Text as `pl:text` draws it, for layouts computed before drawing.

use mlua::{Lua, Table};

use super::function;
use crate::drawing::text;

pub(super) fn create(lua: &Lua) -> mlua::Result<Table> {
    let t = lua.create_table()?;
    t.set("measure", function(lua, "pipeline.text.measure", measure)?)?;
    t.set("bounds", function(lua, "pipeline.text.bounds", bounds)?)?;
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
    let size = em(size, "pipeline.text.measure")?;
    let shape = text::shape(&content);
    Ok((shape.width() * size, shape.height() * size))
}

/// @brief The box of the text's ink, relative to its start on the baseline.
///
/// Unlike `measure` this says where the ink lies: invisible parts
/// (`\\phantom{...}`) take their space without ink, so the box of
/// `'$a + \\phantom{b}$'` is the box of `a +` within the layout of
/// `a + b`. `pl:text` centres the ink box on the point it draws at.
///
/// @lua pipeline.text.bounds(text, size)
/// @param text `string` Text with inline TeX between dollar signs.
/// @param size `number?` One em in world units, as `pl:text`'s `size`.
/// @return `number` Left edge in world units.
/// @return `number` Bottom edge (below the baseline is negative).
/// @return `number` Right edge.
/// @return `number` Top edge.
fn bounds(
    _: &Lua,
    (content, size): (String, Option<f64>),
) -> mlua::Result<(f64, f64, f64, f64)> {
    let size = em(size, "pipeline.text.bounds")?;
    let shape = text::shape(&content);
    Ok((
        shape.min[0] * size,
        shape.min[1] * size,
        shape.max[0] * size,
        shape.max[1] * size,
    ))
}

/// `size` (0.5 by default) when it is a positive number.
fn em(size: Option<f64>, name: &str) -> mlua::Result<f64> {
    let size = size.unwrap_or(0.5);
    if size.is_finite() && size > 0.0 {
        Ok(size)
    } else {
        Err(mlua::Error::runtime(format!(
            "{name}: size must be a positive number"
        )))
    }
}
