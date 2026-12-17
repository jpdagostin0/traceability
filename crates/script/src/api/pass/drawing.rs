//! World-space drawing: lines, polygons, dots, arrows and text.
//!
//! These go into the frame's drawing mesh rather than the model: they are
//! not picked, measured or exported, and take no annotation texture.

use glam::{DMat3, DVec2, DVec3};
use mlua::{Lua, Table, UserDataMethods, Value};

use super::{Pass, error, finite, hex_color};
use crate::config::as_number;
use crate::drawing::{self, ClipRect, LineStyle, text};
use crate::mesh::MeshError;

/// Line width when `opts.width` is left out, in world units.
const DEFAULT_WIDTH: f64 = 0.04;
/// Text size (one em) when `opts.size` is left out, in world units.
const DEFAULT_TEXT_SIZE: f64 = 0.5;
/// Dot radius when `opts.radius` is left out.
const DEFAULT_DOT_RADIUS: f64 = 0.08;
/// Arrow tip length when `opts.tipLength` is left out.
const DEFAULT_TIP: f64 = 0.35;

pub(super) fn add_methods<M: UserDataMethods<Pass>>(methods: &mut M) {
    methods.add_method_mut("line", line);
    methods.add_method_mut("polyline", polyline);
    methods.add_method_mut("polygon", polygon);
    methods.add_method_mut("dot", dot);
    methods.add_method_mut("arrow", arrow);
    methods.add_method_mut("text", text);
    methods.add_method_mut("clip", clip);
}

fn mesh_error(method: &str, e: MeshError) -> mlua::Error {
    error(method, e)
}

fn number(method: &str, opts: Option<&Table>, key: &str) -> mlua::Result<Option<f64>> {
    let Some(opts) = opts else { return Ok(None) };
    match opts.get::<Value>(key)? {
        Value::Nil => Ok(None),
        value => match as_number(&value) {
            Some(n) if n.is_finite() => Ok(Some(n)),
            _ => Err(error(method, format!("opts.{key} must be a finite number"))),
        },
    }
}

fn positive(method: &str, opts: Option<&Table>, key: &str, default: f64) -> mlua::Result<f64> {
    match number(method, opts, key)? {
        None => Ok(default),
        Some(n) if n > 0.0 => Ok(n),
        Some(_) => Err(error(method, format!("opts.{key} must be positive"))),
    }
}

/// A colour from `value`: `0xRRGGBB`, `'#rrggbb'` or `{ r, g, b, a }`.
pub(super) fn color_value(
    method: &str,
    key: &str,
    value: &Value,
) -> mlua::Result<Option<[f32; 4]>> {
    let invalid = || {
        error(
            method,
            format!("opts.{key} must be 0xRRGGBB, '#rrggbb' or {{ r, g, b, a }}"),
        )
    };
    let channel = |hex: u32, shift: u32| ((hex >> shift) & 0xff) as f32 / 255.0;
    let from_hex = |hex: u32| [channel(hex, 16), channel(hex, 8), channel(hex, 0), 1.0];
    match value {
        Value::Nil => Ok(None),
        Value::String(s) => {
            let s = s.to_str()?;
            let hex = s.strip_prefix('#').unwrap_or("");
            match u32::from_str_radix(hex, 16) {
                Ok(n) if hex.len() == 6 => Ok(Some(from_hex(n))),
                _ => Err(invalid()),
            }
        }
        Value::Table(t) => {
            let mut rgba = [1.0f32; 4];
            for (i, slot) in rgba.iter_mut().enumerate() {
                match as_number(&t.get::<Value>(i + 1)?) {
                    Some(n) if n.is_finite() => *slot = n as f32,
                    None if i == 3 => {}
                    _ => return Err(invalid()),
                }
            }
            Ok(Some(rgba))
        }
        value => match as_number(value).and_then(hex_color) {
            Some(hex) => Ok(Some(from_hex(hex))),
            None => Err(invalid()),
        },
    }
}

impl Pass {
    /// Clips what was drawn since index `start` to the clip rectangles and
    /// marks it unlit if `unlit`.
    fn drawn(&mut self, method: &str, start: usize, unlit: bool) -> mlua::Result<()> {
        drawing::clip(&mut self.drawing, start, &self.clips).map_err(|e| mesh_error(method, e))?;
        if unlit {
            self.drawing.mark_unlit(start);
        }
        Ok(())
    }

    /// `opts[key]` as a colour, the current colour when absent, with its
    /// alpha multiplied by `opts[opacity]`.
    fn paint(
        &self,
        method: &str,
        opts: Option<&Table>,
        key: &str,
        opacity: &str,
    ) -> mlua::Result<[f32; 4]> {
        let value = match opts {
            Some(opts) => opts.get::<Value>(key)?,
            None => Value::Nil,
        };
        let mut color = color_value(method, key, &value)?.unwrap_or(self.color);
        if let Some(alpha) = number(method, opts, opacity)? {
            color[3] *= alpha.clamp(0.0, 1.0) as f32;
        }
        Ok(color)
    }

    /// `opts.style`, or flat ribbons when the camera cannot orbit and tubes
    /// when it can.
    fn line_style(&self, method: &str, opts: Option<&Table>) -> mlua::Result<LineStyle> {
        let flat = LineStyle::Flat {
            facing: self.eye[2],
        };
        let Some(opts) = opts else {
            return Ok(if self.view.orbit {
                LineStyle::Tube
            } else {
                flat
            });
        };
        match opts.get::<Value>("style")? {
            Value::Nil if self.view.orbit => Ok(LineStyle::Tube),
            Value::Nil => Ok(flat),
            Value::String(s) if &*s.to_str()? == "flat" => Ok(flat),
            Value::String(s) if &*s.to_str()? == "tube" => Ok(LineStyle::Tube),
            _ => Err(error(method, "opts.style must be 'flat' or 'tube'")),
        }
    }

    /// Mean scale of the transform, for widths and sizes.
    fn width_scale(&self) -> f64 {
        let scale = DMat3::from_mat4(self.transform).determinant().abs().cbrt();
        if scale > 0.0 { scale } else { 1.0 }
    }

    fn point(&self, x: f64, y: f64, z: f64) -> DVec3 {
        self.transform.transform_point3(DVec3::new(x, y, z))
    }
}

/// Points from a flat `{ x1, y1, z1, ... }` list, a list of `{ x, y, z }`
/// (or `{ x, y }`) tables, or an n x 3 (or n x 2) matrix.
fn points(method: &str, pass: &Pass, value: &Value) -> mlua::Result<Vec<DVec3>> {
    let invalid = || {
        error(
            method,
            "points must be { x1, y1, z1, ... }, a list of { x, y, z } or an n x 3 matrix",
        )
    };
    let mut out = Vec::new();
    match value {
        Value::Table(t) => {
            let first = t.raw_get::<Value>(1)?;
            if matches!(first, Value::Table(_)) {
                for entry in t.sequence_values::<Table>() {
                    let p = entry.map_err(|_| invalid())?;
                    let get = |i: usize| -> mlua::Result<Option<f64>> {
                        Ok(as_number(&p.raw_get::<Value>(i)?))
                    };
                    let (Some(x), Some(y)) = (get(1)?, get(2)?) else {
                        return Err(invalid());
                    };
                    out.push(DVec3::new(x, y, get(3)?.unwrap_or(0.0)));
                }
            } else {
                let mut flat = Vec::with_capacity(t.raw_len());
                for v in t.sequence_values::<Value>() {
                    flat.push(as_number(&v?).ok_or_else(invalid)?);
                }
                if flat.len() % 3 != 0 {
                    return Err(error(
                        method,
                        "a flat points list must hold x, y, z triples",
                    ));
                }
                out.extend(
                    flat.as_chunks::<3>()
                        .0
                        .iter()
                        .map(|&[x, y, z]| DVec3::new(x, y, z)),
                );
            }
        }
        Value::UserData(_) => {
            let m = super::to_mat(value).map_err(|e| error(method, e))?;
            if !(2..=3).contains(&m.ncols()) {
                return Err(invalid());
            }
            for i in 0..m.nrows() {
                let z = if m.ncols() == 3 { m[(i, 2)] } else { 0.0 };
                out.push(DVec3::new(m[(i, 0)], m[(i, 1)], z));
            }
        }
        _ => return Err(invalid()),
    }
    if out.iter().any(|p| !p.is_finite()) {
        return Err(error(method, "points must be finite numbers"));
    }
    Ok(out
        .into_iter()
        .map(|p| pass.transform.transform_point3(p))
        .collect())
}

/// @brief Draws a straight line in world space.
///
/// Width is in world units, so lines scale with the camera like the model.
/// Lines are flat ribbons facing the camera when `t.view.orbit` is off (2D
/// views) and round tubes otherwise; `style` overrides that. Lines,
/// polygons, dots, arrows and text are drawn apart from the model: they are
/// not picked, measured or exported to OBJ. Flat drawings (ribbons, discs,
/// polygon fills, text) keep their exact colours in lit views; tubes, balls
/// and cone tips are lit like the model.
///
/// Options: `width` (0.04), `color` (`0xRRGGBB`, `'#rrggbb'` or
/// `{ r, g, b, a }`; the current colour by default), `opacity` (0 to 1) and
/// `style` (`'flat'` or `'tube'`).
///
/// @lua pl:line(x1, y1, z1, x2, y2, z2, opts)
/// @param x1 `number` Start x.
/// @param y1 `number` Start y.
/// @param z1 `number` Start z.
/// @param x2 `number` End x.
/// @param y2 `number` End y.
/// @param z2 `number` End z.
/// @param opts `table?` `{ width, color, opacity, style }`.
/// @code{.lua}
/// pl:line(-2, 0, 0, 2, 0, 0, { width = 0.03, color = 0x66d9ef })
/// @endcode
#[allow(clippy::type_complexity)]
fn line(
    _: &Lua,
    pass: &mut Pass,
    (x1, y1, z1, x2, y2, z2, opts): (f64, f64, f64, f64, f64, f64, Option<Table>),
) -> mlua::Result<()> {
    finite("line", &[x1, y1, z1, x2, y2, z2])?;
    let opts = opts.as_ref();
    let width = positive("line", opts, "width", DEFAULT_WIDTH)? * pass.width_scale();
    let color = pass.paint("line", opts, "color", "opacity")?;
    let style = pass.line_style("line", opts)?;
    let ends = [pass.point(x1, y1, z1), pass.point(x2, y2, z2)];
    let start = pass.drawing.indices.len();
    drawing::polyline(&mut pass.drawing, &ends, width, style, false, color)
        .map_err(|e| mesh_error("line", e))?;
    pass.drawn("line", start, matches!(style, LineStyle::Flat { .. }))?;
    Ok(())
}

/// @brief Draws a thick line through points.
///
/// Joins are mitred. Takes the options of `pl:line` plus `closed`, which
/// joins the last point back to the first.
///
/// @lua pl:polyline(points, opts)
/// @param points `number[]|number[][]|Matrix` `{ x1, y1, z1, x2, ... }`, `{ { x, y, z }, ... }` or an n x 3 matrix.
/// @param opts `table?` `{ width, color, opacity, style, closed }`.
/// @code{.lua}
/// local pts = {}
/// for i = 0, 64 do
///   local x = -3 + 6 * i / 64
///   pts[#pts + 1] = { x, math.sin(2 * x), 0 }
/// end
/// pl:polyline(pts, { color = 0xe6db74 })
/// @endcode
fn polyline(_: &Lua, pass: &mut Pass, (value, opts): (Value, Option<Table>)) -> mlua::Result<()> {
    let opts = opts.as_ref();
    let path = points("polyline", pass, &value)?;
    let width = positive("polyline", opts, "width", DEFAULT_WIDTH)? * pass.width_scale();
    let color = pass.paint("polyline", opts, "color", "opacity")?;
    let style = pass.line_style("polyline", opts)?;
    let closed = flag("polyline", opts, "closed")?.unwrap_or(false);
    let start = pass.drawing.indices.len();
    drawing::polyline(&mut pass.drawing, &path, width, style, closed, color)
        .map_err(|e| mesh_error("polyline", e))?;
    pass.drawn("polyline", start, matches!(style, LineStyle::Flat { .. }))?;
    Ok(())
}

fn flag(method: &str, opts: Option<&Table>, key: &str) -> mlua::Result<Option<bool>> {
    let Some(opts) = opts else { return Ok(None) };
    match opts.get::<Value>(key)? {
        Value::Nil => Ok(None),
        Value::Boolean(b) => Ok(Some(b)),
        _ => Err(error(method, format!("opts.{key} must be a boolean"))),
    }
}

/// @brief Fills a polygon, optionally with an outline.
///
/// The polygon is flattened onto its best-fit plane and filled with the
/// non-zero rule, so it may be concave or self-intersecting. The fill takes
/// the current colour unless `fill` gives one (`false` leaves it out);
/// `stroke` adds an outline of `width` (`pl:line` options apply to it).
///
/// @lua pl:polygon(points, opts)
/// @param points `number[]|number[][]|Matrix` Corners, as for `pl:polyline`.
/// @param opts `table?` `{ fill, fillOpacity, stroke, width, opacity, style }`.
/// @code{.lua}
/// pl:polygon({ { 0, 0 }, { 1, 0 }, { 1, 1 }, { 0, 1 } },
///   { fill = 0xf4d345, fillOpacity = 0.5, stroke = 0xffff00 })
/// @endcode
fn polygon(_: &Lua, pass: &mut Pass, (value, opts): (Value, Option<Table>)) -> mlua::Result<()> {
    let opts = opts.as_ref();
    let corners = points("polygon", pass, &value)?;
    let no_fill = matches!(
        opts.map(|o| o.get::<Value>("fill")).transpose()?,
        Some(Value::Boolean(false))
    );
    if !no_fill {
        let fill = pass.paint("polygon", opts, "fill", "fillOpacity")?;
        if fill[3] > 0.0 {
            let start = pass.drawing.indices.len();
            drawing::polygon(&mut pass.drawing, &corners, fill)
                .map_err(|e| mesh_error("polygon", e))?;
            pass.drawn("polygon", start, true)?;
        }
    }
    let stroke = match opts {
        Some(o) => o.get::<Value>("stroke")?,
        None => Value::Nil,
    };
    if !stroke.is_nil() {
        let color = pass.paint("polygon", opts, "stroke", "opacity")?;
        let width = positive("polygon", opts, "width", DEFAULT_WIDTH)? * pass.width_scale();
        let style = pass.line_style("polygon", opts)?;
        let start = pass.drawing.indices.len();
        drawing::polyline(&mut pass.drawing, &corners, width, style, true, color)
            .map_err(|e| mesh_error("polygon", e))?;
        pass.drawn("polygon", start, matches!(style, LineStyle::Flat { .. }))?;
    }
    Ok(())
}

/// @brief Draws a dot: a disc facing the camera in 2D views, a ball in 3D.
///
/// @lua pl:dot(x, y, z, opts)
/// @param x `number` Centre x.
/// @param y `number` Centre y.
/// @param z `number` Centre z.
/// @param opts `table?` `{ radius = 0.08, color, opacity, style }`.
/// @code{.lua}
/// pl:dot(1, 2, 0, { color = 0xfc6255 })
/// @endcode
fn dot(
    _: &Lua,
    pass: &mut Pass,
    (x, y, z, opts): (f64, f64, f64, Option<Table>),
) -> mlua::Result<()> {
    finite("dot", &[x, y, z])?;
    let opts = opts.as_ref();
    let radius = positive("dot", opts, "radius", DEFAULT_DOT_RADIUS)? * pass.width_scale();
    let color = pass.paint("dot", opts, "color", "opacity")?;
    let centre = pass.point(x, y, z);
    let style = pass.line_style("dot", opts)?;
    let start = pass.drawing.indices.len();
    match style {
        LineStyle::Flat { facing } => {
            drawing::disc(&mut pass.drawing, centre, radius, facing, color)
        }
        LineStyle::Tube => drawing::ball(&mut pass.drawing, centre, radius, color),
    }
    .map_err(|e| mesh_error("dot", e))?;
    pass.drawn("dot", start, matches!(style, LineStyle::Flat { .. }))?;
    Ok(())
}

/// @brief Draws an arrow from one point to another.
///
/// The tip ends exactly at the second point. Its length is `tipLength`
/// (0.35) but at most `maxTipRatio` (0.25) of the arrow, and its width
/// `tipWidth` (the tip length). Takes the options of `pl:line` too: in
/// tube style the tip is a cone.
///
/// @lua pl:arrow(x1, y1, z1, x2, y2, z2, opts)
/// @param x1 `number` Tail x.
/// @param y1 `number` Tail y.
/// @param z1 `number` Tail z.
/// @param x2 `number` Tip x.
/// @param y2 `number` Tip y.
/// @param z2 `number` Tip z.
/// @param opts `table?` `{ width, color, opacity, style, tipLength, tipWidth, maxTipRatio }`.
/// @code{.lua}
/// pl:arrow(0, 0, 0, 1, 2, 0, { color = 0x83c167, width = 0.05 })
/// @endcode
#[allow(clippy::type_complexity)]
fn arrow(
    _: &Lua,
    pass: &mut Pass,
    (x1, y1, z1, x2, y2, z2, opts): (f64, f64, f64, f64, f64, f64, Option<Table>),
) -> mlua::Result<()> {
    finite("arrow", &[x1, y1, z1, x2, y2, z2])?;
    let opts = opts.as_ref();
    let scale = pass.width_scale();
    let width = positive("arrow", opts, "width", DEFAULT_WIDTH)? * scale;
    let color = pass.paint("arrow", opts, "color", "opacity")?;
    let style = pass.line_style("arrow", opts)?;
    let (from, to) = (pass.point(x1, y1, z1), pass.point(x2, y2, z2));
    let ratio = positive("arrow", opts, "maxTipRatio", 0.25)?;
    let tip =
        (positive("arrow", opts, "tipLength", DEFAULT_TIP)? * scale).min(ratio * from.distance(to));
    let tip_width = number("arrow", opts, "tipWidth")?.map_or(tip, |w| w * scale);
    let start = pass.drawing.indices.len();
    drawing::arrow(
        &mut pass.drawing,
        from,
        to,
        width,
        tip,
        tip_width,
        style,
        color,
    )
    .map_err(|e| mesh_error("arrow", e))?;
    pass.drawn("arrow", start, matches!(style, LineStyle::Flat { .. }))?;
    Ok(())
}

/// @brief Clips later drawings to a rectangle.
///
/// The rectangle runs from `x0, y0` to `x1, y1` in the xy plane of the
/// current transform; lines, polygons, dots, arrows and text drawn after it
/// keep only their part over the rectangle (at any z). A second clip cuts to
/// the overlap of both. `pl:pop` ends the clips set since its `pl:push`.
/// Surfaces and solids are not clipped.
///
/// @lua pl:clip(x0, y0, x1, y1)
/// @param x0 `number` Left edge.
/// @param y0 `number` Bottom edge.
/// @param x1 `number` Right edge.
/// @param y1 `number` Top edge.
/// @code{.lua}
/// pl:push()
/// pl:clip(-1, -1, 1, 1)
/// pl:line(-3, 0, 0, 3, 0, 0) -- drawn from -1 to 1
/// pl:pop()
/// @endcode
fn clip(_: &Lua, pass: &mut Pass, (x0, y0, x1, y1): (f64, f64, f64, f64)) -> mlua::Result<()> {
    finite("clip", &[x0, y0, x1, y1])?;
    if pass.transform.determinant().abs() < 1e-300 {
        return Err(error("clip", "the transform is flat (a zero scale)"));
    }
    pass.clips.push(ClipRect {
        to_local: pass.transform.inverse(),
        min: DVec2::new(x0.min(x1), y0.min(y1)),
        max: DVec2::new(x0.max(x1), y0.max(y1)),
    });
    Ok(())
}

/// Fractions of the text box at the anchor point: 0 left / bottom, 1 right / top.
fn anchor(opts: Option<&Table>) -> mlua::Result<(f64, f64)> {
    let Some(opts) = opts else {
        return Ok((0.5, 0.5));
    };
    let invalid = || {
        error(
            "text",
            "opts.anchor must be words of 'left', 'right', 'top', 'bottom', 'center' or { ax, ay }",
        )
    };
    match opts.get::<Value>("anchor")? {
        Value::Nil => Ok((0.5, 0.5)),
        Value::String(s) => {
            let mut at = (0.5, 0.5);
            for word in s.to_str()?.split_whitespace() {
                match word {
                    "left" => at.0 = 0.0,
                    "right" => at.0 = 1.0,
                    "top" => at.1 = 1.0,
                    "bottom" => at.1 = 0.0,
                    "center" => {}
                    _ => return Err(invalid()),
                }
            }
            Ok(at)
        }
        Value::Table(t) => match (as_number(&t.get(1)?), as_number(&t.get(2)?)) {
            (Some(ax), Some(ay)) if ax.is_finite() && ay.is_finite() => Ok((ax, ay)),
            _ => Err(invalid()),
        },
        _ => Err(invalid()),
    }
}

/// @brief Draws text at a point in world space.
///
/// `$...$` is typeset as TeX (MathJax, in the browser), the rest as text.
/// The glyphs are filled outlines in the drawing mesh, so they scale with
/// the camera and appear in stills, PDF figures and video. `size` is one
/// em in world units (0.5). The text box is placed so that `anchor` (the
/// centre by default; `'left'`, `'top right'`, ... or `{ ax, ay }` as
/// fractions of the box) sits at the point. It lies in the xy plane of the
/// current transform, or faces the keyframed camera of the frame with
/// `billboard` (the default while the camera can orbit).
///
/// @lua pl:text(x, y, z, text, opts)
/// @param x `number` Anchor x.
/// @param y `number` Anchor y.
/// @param z `number` Anchor z.
/// @param text `string` Text with inline TeX; `\color{red}{x}` and
/// `\textcolor{#83C167}{y}` colour parts of it (keeping `opacity`).
/// @param opts `table?` `{ size, color, opacity, anchor, billboard }`.
/// @code{.lua}
/// pl:text(0, 2, 0, 'Area $= \\pi r^2$', { size = 0.6, color = 0xffff00 })
/// @endcode
fn text(
    _: &Lua,
    pass: &mut Pass,
    (x, y, z, content, opts): (f64, f64, f64, String, Option<Table>),
) -> mlua::Result<()> {
    finite("text", &[x, y, z])?;
    let opts = opts.as_ref();
    let size = positive("text", opts, "size", DEFAULT_TEXT_SIZE)?;
    let color = pass.paint("text", opts, "color", "opacity")?;
    let (ax, ay) = anchor(opts)?;
    let billboard = flag("text", opts, "billboard")?.unwrap_or(pass.view.orbit);
    let (right, up) = if billboard {
        let scale = pass.width_scale();
        (pass.eye[0] * scale, pass.eye[1] * scale)
    } else {
        let axes = DMat3::from_mat4(pass.transform);
        (axes * DVec3::X, axes * DVec3::Y)
    };
    let (right, up) = (right * size, up * size);
    let shape = text::shape(&content);
    let corner = [
        shape.min[0] + ax * shape.width(),
        shape.min[1] + ay * shape.height(),
    ];
    let origin = pass.point(x, y, z) - corner[0] * right - corner[1] * up;
    let start = pass.drawing.indices.len();
    drawing::place(
        &mut pass.drawing,
        &shape.triangles,
        origin,
        right,
        up,
        color,
    )
    .map_err(|e| mesh_error("text", e))?;
    // Glyphs keep their exact colours in lit scenes too.
    pass.drawn("text", start, true)?;
    Ok(())
}

#[cfg(test)]
mod tests;
