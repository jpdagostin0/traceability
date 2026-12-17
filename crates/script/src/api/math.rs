//! @luamodule pipeline.math
//!
//! Scalar helpers for shaping values over time and space.

use mlua::{Lua, Table};

use super::function;

pub(super) fn create(lua: &Lua) -> mlua::Result<Table> {
    let math = lua.create_table()?;
    math.set("lerp", function(lua, "pipeline.math.lerp", lerp)?)?;
    math.set("clamp", function(lua, "pipeline.math.clamp", clamp)?)?;
    math.set(
        "smoothstep",
        function(lua, "pipeline.math.smoothstep", smoothstep)?,
    )?;
    math.set("remap", function(lua, "pipeline.math.remap", remap)?)?;
    Ok(math)
}

/// @brief Interpolates linearly between two numbers.
///
/// `t` is not clamped, so values outside `[0, 1]` extrapolate.
///
/// @lua pipeline.math.lerp(a, b, t)
/// @param a `number` Value at `t = 0`.
/// @param b `number` Value at `t = 1`.
/// @param t `number` Interpolation factor.
/// @return `number` `a + (b - a) * t`.
/// @code{.lua}
/// local r = pipeline.math.lerp(0.5, 1.5, pipeline.timeline.getProgress())
/// @endcode
fn lerp(_: &Lua, (a, b, t): (f64, f64, f64)) -> mlua::Result<f64> {
    Ok(a + (b - a) * t)
}

/// @brief Limits a number to a range.
///
/// @lua pipeline.math.clamp(x, lo, hi)
/// @param x `number` Value to limit.
/// @param lo `number` Lower bound.
/// @param hi `number` Upper bound.
/// @return `number` `lo` if `x < lo`, `hi` if `x > hi`, `x` otherwise.
fn clamp(_: &Lua, (x, lo, hi): (f64, f64, f64)) -> mlua::Result<f64> {
    Ok(if x < lo {
        lo
    } else if x > hi {
        hi
    } else {
        x
    })
}

/// @brief Smooth Hermite step from 0 to 1 as `x` goes from `lo` to `hi`.
///
/// Flat at both ends, so it is a good way to ease a value in and out.
/// When `lo == hi` the result jumps from 0 to 1 at that point.
///
/// @lua pipeline.math.smoothstep(lo, hi, x)
/// @param lo `number` Where the step starts.
/// @param hi `number` Where the step ends.
/// @param x `number` Input value.
/// @return `number` A value in `[0, 1]`.
/// @code{.lua}
/// local fade = pipeline.math.smoothstep(2, 4, pipeline.timeline.getTime())
/// @endcode
fn smoothstep(_: &Lua, (lo, hi, x): (f64, f64, f64)) -> mlua::Result<f64> {
    if lo == hi {
        return Ok(if x < lo { 0.0 } else { 1.0 });
    }
    let t = ((x - lo) / (hi - lo)).clamp(0.0, 1.0);
    Ok(t * t * (3.0 - 2.0 * t))
}

/// @brief Maps a number from one range onto another.
///
/// The input is not clamped. When `a == b` the result is `c`.
///
/// @lua pipeline.math.remap(x, a, b, c, d)
/// @param x `number` Value in the source range.
/// @param a `number` Start of the source range.
/// @param b `number` End of the source range.
/// @param c `number` Start of the target range.
/// @param d `number` End of the target range.
/// @return `number` `c + (x - a) * (d - c) / (b - a)`.
/// @code{.lua}
/// local angle = pipeline.math.remap(u, 0, 1, 0, 2 * math.pi)
/// @endcode
fn remap(_: &Lua, (x, a, b, c, d): (f64, f64, f64, f64, f64)) -> mlua::Result<f64> {
    if a == b {
        return Ok(c);
    }
    Ok(c + (x - a) * (d - c) / (b - a))
}
