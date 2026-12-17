//! @luamodule Pass
//!
//! Records what a frame draws. `pipeline.draw` receives one; every shape is
//! placed by the current transform and painted in the current colour.

use glam::{DMat4, DVec3};
use mlua::{AnyUserData, Function, Lua, MetaMethod, Table, UserData, UserDataMethods, Value};

use crate::config::as_number;
use crate::frame::Label;
use crate::mesh::{Grid, MAX_SEGMENTS, Mesh, Tessellator};
use crate::shapes;

/// Deepest transform stack `pass:push` allows.
const MAX_DEPTH: usize = 64;
/// Most labels one frame may hold.
const MAX_LABELS: usize = 10_000;

/// Frame recorder behind the `Pass` userdata. One lives as long as the Lua
/// state and is reset before each frame, so its buffers are reused.
#[derive(Debug)]
pub(crate) struct Pass {
    pub mesh: Mesh,
    pub labels: Vec<Label>,
    tessellator: Tessellator,
    points: Vec<DVec3>,
    transform: DMat4,
    stack: Vec<DMat4>,
    color: [f32; 4],
    segments: Grid,
}

impl Pass {
    pub fn new(segments: Grid) -> Pass {
        Pass {
            mesh: Mesh::default(),
            labels: Vec::new(),
            tessellator: Tessellator::default(),
            points: Vec::new(),
            transform: DMat4::IDENTITY,
            stack: Vec::new(),
            color: [1.0; 4],
            segments,
        }
    }

    /// Clears the recorded frame and restores the default state.
    pub fn reset(&mut self) {
        self.mesh.clear();
        self.labels.clear();
        self.transform = DMat4::IDENTITY;
        self.stack.clear();
        self.color = [1.0; 4];
    }

    /// Tessellates `f` over the unit parameter square through the current
    /// transform.
    fn add(&mut self, grid: Grid, f: impl Fn(f64, f64) -> DVec3) -> mlua::Result<()> {
        let mut points = std::mem::take(&mut self.points);
        points.clear();
        points.extend((0..grid.vertex_count()).map(|k| {
            let (u, v) = grid.uv(k);
            self.transform.transform_point3(f(u, v))
        }));
        let result = self
            .tessellator
            .add(grid, &points, self.color, &mut self.mesh);
        self.points = points;
        result.map_err(mlua::Error::external)
    }
}

impl UserData for Pass {
    fn add_methods<M: UserDataMethods<Self>>(methods: &mut M) {
        methods.add_method_mut("setColor", set_color);
        methods.add_method_mut("push", push);
        methods.add_method_mut("pop", pop);
        methods.add_method_mut("origin", origin);
        methods.add_method_mut("translate", translate);
        methods.add_method_mut("rotate", rotate);
        methods.add_method_mut("scale", scale);
        methods.add_function("surface", surface);
        methods.add_method_mut("sphere", sphere);
        methods.add_method_mut("torus", torus);
        methods.add_method_mut("label", label);
        methods.add_meta_method(MetaMethod::ToString, |_, _, ()| Ok("Pass"));
    }
}

fn error(method: &str, message: impl std::fmt::Display) -> mlua::Error {
    mlua::Error::runtime(format!("pass:{method}: {message}"))
}

fn finite(method: &str, values: &[f64]) -> mlua::Result<()> {
    match values.iter().all(|v| v.is_finite()) {
        true => Ok(()),
        false => Err(error(method, "arguments must be finite numbers")),
    }
}

/// @brief Sets the colour of what is drawn next.
///
/// Takes red, green, blue and optional alpha components from 0 to 1, or a
/// single `0xRRGGBB` number optionally followed by alpha. The colour starts
/// out white at the beginning of every frame.
///
/// @lua pass:setColor(r, g, b, a)
/// @param r `number` Red, or the whole colour as `0xRRGGBB` when `b` is omitted.
/// @param g `number?` Green; alpha when `r` is a hex colour.
/// @param b `number?` Blue.
/// @param a `number?` Alpha, 1 by default.
/// @code{.lua}
/// pass:setColor(0xa6e22e)
/// pass:setColor(1, 0.4, 0.2)
/// pass:setColor(0x66d9ef, 0.5)
/// @endcode
fn set_color(
    _: &Lua,
    pass: &mut Pass,
    (r, g, b, a): (f64, Option<f64>, Option<f64>, Option<f64>),
) -> mlua::Result<()> {
    let color = match (g, b) {
        (alpha, None) => {
            if r.fract() != 0.0 || !(0.0..=f64::from(0xff_ff_ffu32)).contains(&r) {
                return Err(error(
                    "setColor",
                    "a single colour must be a 0xRRGGBB number",
                ));
            }
            let hex = r as u32;
            let channel = |shift: u32| f64::from((hex >> shift) & 0xff) / 255.0;
            [channel(16), channel(8), channel(0), alpha.unwrap_or(1.0)]
        }
        (Some(g), Some(b)) => [r, g, b, a.unwrap_or(1.0)],
        (None, Some(_)) => return Err(error("setColor", "green is missing")),
    };
    finite("setColor", &color)?;
    pass.color = color.map(|c| c as f32);
    Ok(())
}

/// @brief Saves the current transform on a stack.
///
/// Pair every `push` with a `pop`. The stack holds up to 64 transforms.
///
/// @lua pass:push()
/// @code{.lua}
/// pass:push()
/// pass:translate(2, 0, 0)
/// pass:sphere(0, 0, 0, 0.5)
/// pass:pop()
/// @endcode
fn push(_: &Lua, pass: &mut Pass, _: ()) -> mlua::Result<()> {
    if pass.stack.len() >= MAX_DEPTH {
        return Err(error(
            "push",
            format!("the transform stack is full ({MAX_DEPTH} entries)"),
        ));
    }
    pass.stack.push(pass.transform);
    Ok(())
}

/// @brief Restores the transform saved by the matching `pass:push`.
///
/// @lua pass:pop()
fn pop(_: &Lua, pass: &mut Pass, _: ()) -> mlua::Result<()> {
    pass.transform = pass
        .stack
        .pop()
        .ok_or_else(|| error("pop", "no matching pass:push"))?;
    Ok(())
}

/// @brief Resets the transform to the identity.
///
/// The saved stack is left alone.
///
/// @lua pass:origin()
fn origin(_: &Lua, pass: &mut Pass, _: ()) -> mlua::Result<()> {
    pass.transform = DMat4::IDENTITY;
    Ok(())
}

/// @brief Moves what is drawn next.
///
/// @lua pass:translate(x, y, z)
/// @param x `number` Offset along x.
/// @param y `number?` Offset along y, 0 by default.
/// @param z `number?` Offset along z, 0 by default.
fn translate(
    _: &Lua,
    pass: &mut Pass,
    (x, y, z): (f64, Option<f64>, Option<f64>),
) -> mlua::Result<()> {
    let offset = DVec3::new(x, y.unwrap_or(0.0), z.unwrap_or(0.0));
    finite("translate", &offset.to_array())?;
    pass.transform *= DMat4::from_translation(offset);
    Ok(())
}

/// @brief Rotates what is drawn next about an axis through the origin.
///
/// @lua pass:rotate(angle, ax, ay, az)
/// @param angle `number` Radians, counter-clockwise looking down the axis.
/// @param ax `number?` Axis x; the axis defaults to `0, 1, 0` (up).
/// @param ay `number?` Axis y.
/// @param az `number?` Axis z.
/// @code{.lua}
/// pass:rotate(math.pi / 2, 1, 0, 0)
/// @endcode
fn rotate(
    _: &Lua,
    pass: &mut Pass,
    (angle, ax, ay, az): (f64, Option<f64>, Option<f64>, Option<f64>),
) -> mlua::Result<()> {
    let axis = match (ax, ay, az) {
        (None, None, None) => DVec3::Y,
        (x, y, z) => DVec3::new(x.unwrap_or(0.0), y.unwrap_or(0.0), z.unwrap_or(0.0)),
    };
    finite("rotate", &[angle, axis.x, axis.y, axis.z])?;
    let axis = axis
        .try_normalize()
        .ok_or_else(|| error("rotate", "the axis must not be zero"))?;
    pass.transform *= DMat4::from_axis_angle(axis, angle);
    Ok(())
}

/// @brief Scales what is drawn next.
///
/// @lua pass:scale(x, y, z)
/// @param x `number` Factor along x.
/// @param y `number?` Factor along y, `x` by default.
/// @param z `number?` Factor along z, `x` by default.
/// @code{.lua}
/// pass:scale(1, 0.6, 1) -- squash vertically
/// @endcode
fn scale(_: &Lua, pass: &mut Pass, (x, y, z): (f64, Option<f64>, Option<f64>)) -> mlua::Result<()> {
    let factor = DVec3::new(x, y.unwrap_or(x), z.unwrap_or(x));
    finite("scale", &factor.to_array())?;
    pass.transform *= DMat4::from_scale(factor);
    Ok(())
}

/// @brief Tessellates a parametric surface.
///
/// `fn` is called once per grid vertex with the surface parameters and
/// returns a point. Mesh UVs are the parameters remapped to 0..1 whatever
/// the ranges are, so labels follow the surface as it deforms. Normals are
/// smooth, including across a seam where the surface closes on itself, and
/// point outwards when the surface is closed.
///
/// Options: `u = { min, max }` and `v = { min, max }` (both `{ 0, 1 }` by
/// default) and `segments = { nu, nv }` (`t.surface.segments` by default).
///
/// @lua pass:surface(fn, opts)
/// @param fn `fun(u: number, v: number): number, number, number` Maps parameters to a point.
/// @param opts `table?` Ranges and tessellation.
/// @code{.lua}
/// -- An ellipsoid
/// pass:surface(function(u, v)
///   return 1.5 * math.sin(v) * math.cos(u), math.cos(v), math.sin(v) * math.sin(u)
/// end, { u = { 0, 2 * math.pi }, v = { 0, math.pi } })
/// @endcode
fn surface(_: &Lua, (this, f, opts): (AnyUserData, Function, Option<Table>)) -> mlua::Result<()> {
    let (u0, u1) = range(opts.as_ref(), "u")?;
    let (v0, v1) = range(opts.as_ref(), "v")?;
    let segments = segments(opts.as_ref())?;
    let (grid, transform, mut points) = {
        let mut pass = this.borrow_mut::<Pass>()?;
        (
            segments.unwrap_or(pass.segments),
            pass.transform,
            std::mem::take(&mut pass.points),
        )
    };
    points.clear();
    points.reserve(grid.vertex_count());
    let evaluated = (|| {
        for k in 0..grid.vertex_count() {
            let (s, t) = grid.uv(k);
            let (u, v) = (u0 + (u1 - u0) * s, v0 + (v1 - v0) * t);
            let (x, y, z) = f.call::<(Value, Value, Value)>((u, v))?;
            match (as_number(&x), as_number(&y), as_number(&z)) {
                (Some(x), Some(y), Some(z)) if x.is_finite() && y.is_finite() && z.is_finite() => {
                    points.push(transform.transform_point3(DVec3::new(x, y, z)));
                }
                _ => {
                    let shown = [x, y, z].map(|c| match c {
                        Value::Integer(i) => i.to_string(),
                        Value::Number(n) => n.to_string(),
                        other => other.type_name().to_owned(),
                    });
                    return Err(error(
                        "surface",
                        format!(
                            "fn({u}, {v}) must return three finite numbers, got {}, {}, {}",
                            shown[0], shown[1], shown[2]
                        ),
                    ));
                }
            }
        }
        Ok(())
    })();
    let mut pass = this.borrow_mut::<Pass>()?;
    let pass = &mut *pass;
    let result = evaluated.and_then(|()| {
        pass.tessellator
            .add(grid, &points, pass.color, &mut pass.mesh)
            .map_err(mlua::Error::external)
    });
    pass.points = points;
    result
}

fn range(opts: Option<&Table>, key: &str) -> mlua::Result<(f64, f64)> {
    let Some(opts) = opts else {
        return Ok((0.0, 1.0));
    };
    match opts.get::<Value>(key)? {
        Value::Nil => Ok((0.0, 1.0)),
        Value::Table(t) => match (as_number(&t.get(1)?), as_number(&t.get(2)?)) {
            (Some(lo), Some(hi)) if lo.is_finite() && hi.is_finite() => Ok((lo, hi)),
            _ => Err(error(
                "surface",
                format!("opts.{key} must be {{ min, max }}"),
            )),
        },
        other => Err(error(
            "surface",
            format!("opts.{key} must be a table, got {}", other.type_name()),
        )),
    }
}

fn segments(opts: Option<&Table>) -> mlua::Result<Option<Grid>> {
    let Some(opts) = opts else { return Ok(None) };
    let invalid = || {
        error(
            "surface",
            format!("opts.segments must be {{ nu, nv }} with integers from 1 to {MAX_SEGMENTS}"),
        )
    };
    match opts.get::<Value>("segments")? {
        Value::Nil => Ok(None),
        Value::Table(t) => {
            let count = |v: Value| {
                as_number(&v)
                    .filter(|n| n.fract() == 0.0 && *n >= 1.0 && *n <= f64::from(MAX_SEGMENTS))
            };
            match (count(t.get(1)?), count(t.get(2)?)) {
                (Some(nu), Some(nv)) => Grid::new(nu as u32, nv as u32)
                    .map(Some)
                    .ok_or_else(invalid),
                _ => Err(invalid()),
            }
        }
        _ => Err(invalid()),
    }
}

/// @brief Draws a sphere.
///
/// Its poles lie on the y axis; `u` runs around it and `v` from the top pole
/// to the bottom one. Tessellated with `t.surface.segments`.
///
/// @lua pass:sphere(x, y, z, radius)
/// @param x `number` Centre x.
/// @param y `number` Centre y.
/// @param z `number` Centre z.
/// @param radius `number` Radius.
/// @code{.lua}
/// pass:sphere(0, 1, 0, 0.5)
/// @endcode
fn sphere(_: &Lua, pass: &mut Pass, (x, y, z, radius): (f64, f64, f64, f64)) -> mlua::Result<()> {
    finite("sphere", &[x, y, z, radius])?;
    let centre = DVec3::new(x, y, z);
    pass.add(pass.segments, |u, v| centre + shapes::sphere(radius, u, v))
}

/// @brief Draws a torus lying in the xz plane.
///
/// `u` runs around the ring and `v` around the tube. Its volume is
/// `2 pi^2 R r^2` for ring radius `R` and tube radius `r`. Tessellated with
/// `t.surface.segments`.
///
/// @lua pass:torus(x, y, z, radius, thickness)
/// @param x `number` Centre x.
/// @param y `number` Centre y.
/// @param z `number` Centre z.
/// @param radius `number` Ring radius, from the centre to the middle of the tube.
/// @param thickness `number` Tube radius.
/// @code{.lua}
/// pass:torus(0, 0, 0, 1.2, 0.4)
/// @endcode
fn torus(
    _: &Lua,
    pass: &mut Pass,
    (x, y, z, radius, thickness): (f64, f64, f64, f64, f64),
) -> mlua::Result<()> {
    finite("torus", &[x, y, z, radius, thickness])?;
    let centre = DVec3::new(x, y, z);
    pass.add(pass.segments, |u, v| {
        centre + shapes::torus(radius, thickness, u, v)
    })
}

/// @brief Pins an annotation to the surface.
///
/// The position is in UV space, `v` running from top to bottom, so the label
/// stays on the same spot as the surface deforms. Text between dollar signs
/// is typeset as TeX.
///
/// @lua pass:label(u, v, text)
/// @param u `number` Horizontal position, 0 to 1.
/// @param v `number` Vertical position, 0 to 1.
/// @param text `string` Label text with inline TeX.
/// @code{.lua}
/// pass:label(0.25, 0.5, '$V = 2\\pi^2 R r^2$')
/// @endcode
fn label(_: &Lua, pass: &mut Pass, (u, v, text): (f64, f64, String)) -> mlua::Result<()> {
    finite("label", &[u, v])?;
    if pass.labels.len() >= MAX_LABELS {
        return Err(error(
            "label",
            format!("a frame holds at most {MAX_LABELS} labels"),
        ));
    }
    pass.labels.push(Label {
        u: u as f32,
        v: v as f32,
        text,
    });
    Ok(())
}
