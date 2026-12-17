//! @luamodule pipeline.math
//!
//! Small numeric helpers missing from Lua 5.1.

/// @brief Linear interpolation.
/// @lua pipeline.math.lerp(a, b, t)
/// @param a `number` Value at `t = 0`.
/// @param b `number` Value at `t = 1`.
/// @param t `number` Interpolation factor, not clamped.
/// @return `number`
fn lerp(a: f64, b: f64, t: f64) -> f64 {
    a + (b - a) * t
}

/// Limits `x` to `[lo, hi]`.
/// @lua pipeline.math.clamp(x, lo, hi)
/// @param x `number`
/// @param lo `number`
/// @param hi `number`
/// @return `number`
fn clamp(x: f64, lo: f64, hi: f64) -> f64 {
    x.max(lo).min(hi)
}

/// @brief Hermite step between two edges.
/// @lua pipeline.math.smoothstep(lo, hi, x)
/// @param lo `number` Lower edge.
/// @param hi `number` Upper edge.
/// @param x `number`
/// @return `number` 0 below `lo`, 1 above `hi`, smooth in between.
fn smoothstep(lo: f64, hi: f64, x: f64) -> f64 {
    let t = clamp((x - lo) / (hi - lo), 0.0, 1.0);
    t * t * (3.0 - 2.0 * t)
}

/// @brief Maps `x` from `[a, b]` to `[c, d]`.
/// @lua pipeline.math.remap(x, a, b, c, d)
/// @param x `number`
/// @param a `number`
/// @param b `number`
/// @param c `number`
/// @param d `number`
/// @return `number`
fn remap(x: f64, a: f64, b: f64, c: f64, d: f64) -> f64 {
    lerp(c, d, (x - a) / (b - a))
}
