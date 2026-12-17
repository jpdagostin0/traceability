//! @luamodule Pass
//!
//! Records what a frame draws. `pipeline.draw` receives one; every shape is
//! placed by the current transform and painted in the current colour.

mod annotations;
mod drawing;
mod solids;

use glam::{DMat3, DMat4, DVec3};
use mlua::{AnyUserData, Function, Lua, MetaMethod, Table, UserData, UserDataMethods, Value};

use super::mat::to_mat;
use crate::config::{CameraKey, ViewOptions, as_number, segment_count};
use crate::drawing::ClipRect;
use crate::frame::{Callout, Label, Shape, Stroke};
use crate::measure::measure;
use crate::mesh::{Grid, MAX_SEGMENTS, Mesh, Patch, Tessellator};
use crate::shapes;

pub(crate) use annotations::{AutoOptions, auto_options};

/// Deepest transform stack `pl:push` allows.
const MAX_DEPTH: usize = 64;
/// Most labels, strokes or callouts one frame may hold, each.
const MAX_LABELS: usize = 10_000;

/// Frame recorder behind the `Pass` userdata. One lives as long as the Lua
/// state and is reset before each frame, so its buffers are reused.
#[derive(Debug)]
pub(crate) struct Pass {
    pub mesh: Mesh,
    pub labels: Vec<Label>,
    pub strokes: Vec<Stroke>,
    pub callouts: Vec<Callout>,
    pub shapes: Vec<Shape>,
    /// Lines, polygons and text of `pl:line`, `pl:polygon`, `pl:text`, ...
    pub drawing: Mesh,
    /// Signed volume of flat shapes, which the frame volume leaves out.
    pub flat_volume: f64,
    /// Set by `pl:autoAnnotate` for this frame: `Some(None)` turns
    /// automatic annotation off, `None` leaves it to the configuration.
    pub auto: Option<Option<AutoOptions>>,
    /// `t.annotations`, the defaults of `pl:autoAnnotate`.
    auto_defaults: AutoOptions,
    stroke_points: usize,
    tessellator: Tessellator,
    points: Vec<DVec3>,
    transform: DMat4,
    /// Saved transforms and how many clip rectangles each had.
    stack: Vec<(DMat4, usize)>,
    /// Rectangles of `pl:clip` that cut drawings, innermost last.
    clips: Vec<ClipRect>,
    color: [f32; 4],
    segments: Grid,
    view: ViewOptions,
    /// Right, up and back axes of the keyframed camera at this frame's time,
    /// or of a camera facing down `-z`.
    eye: [DVec3; 3],
}

impl Pass {
    pub fn new(segments: Grid, auto_defaults: AutoOptions, view: ViewOptions) -> Pass {
        Pass {
            mesh: Mesh::default(),
            labels: Vec::new(),
            strokes: Vec::new(),
            callouts: Vec::new(),
            shapes: Vec::new(),
            drawing: Mesh::default(),
            flat_volume: 0.0,
            auto: None,
            auto_defaults,
            stroke_points: 0,
            tessellator: Tessellator::default(),
            points: Vec::new(),
            transform: DMat4::IDENTITY,
            stack: Vec::new(),
            clips: Vec::new(),
            color: [1.0; 4],
            segments,
            view,
            eye: [DVec3::X, DVec3::Y, DVec3::Z],
        }
    }

    /// Clears the recorded frame and restores the default state, for a frame
    /// seen from `camera` (the keyframed one, if any).
    pub fn reset(&mut self, camera: Option<&CameraKey>) {
        self.eye = camera.map_or([DVec3::X, DVec3::Y, DVec3::Z], camera_axes);
        self.mesh.clear();
        self.drawing.clear();
        self.labels.clear();
        self.strokes.clear();
        self.callouts.clear();
        self.shapes.clear();
        self.flat_volume = 0.0;
        self.auto = None;
        self.stroke_points = 0;
        self.transform = DMat4::IDENTITY;
        self.stack.clear();
        self.clips.clear();
        self.color = [1.0; 4];
    }

    /// Restores the default transform and colour, keeping what was drawn.
    pub fn reset_state(&mut self) {
        self.transform = DMat4::IDENTITY;
        self.stack.clear();
        self.clips.clear();
        self.color = [1.0; 4];
    }

    /// Mean scale of the current transform, for reporting dimensions.
    fn scale_factor(&self) -> f64 {
        DMat3::from_mat4(self.transform).determinant().abs().cbrt()
    }

    /// Where the mesh ends, to measure what is added next.
    fn mark(&self) -> (usize, usize) {
        (self.mesh.positions.len(), self.mesh.indices.len())
    }

    /// Records the shape added since `mark`.
    fn record(
        &mut self,
        mark: (usize, usize),
        kind: &'static str,
        name: Option<String>,
        dimensions: &[(&'static str, f64)],
        flat: bool,
    ) {
        let (first_vertex, first_index) = mark;
        let positions = &self.mesh.positions[first_vertex..];
        let Some(first) = positions.first() else {
            return;
        };
        let (min, max) = positions.iter().fold((*first, *first), |(lo, hi), p| {
            (
                [lo[0].min(p[0]), lo[1].min(p[1]), lo[2].min(p[2])],
                [hi[0].max(p[0]), hi[1].max(p[1]), hi[2].max(p[2])],
            )
        });
        let volume = measure(&self.mesh.positions, &self.mesh.indices[first_index..]).volume;
        if flat {
            self.flat_volume += volume;
        }
        let scale = self.scale_factor();
        self.shapes.push(Shape {
            kind,
            name: name.unwrap_or_else(|| kind.to_owned()),
            first_triangle: (first_index / 3) as u32,
            triangle_count: ((self.mesh.indices.len() - first_index) / 3) as u32,
            dimensions: dimensions.iter().map(|&(k, v)| (k, v * scale)).collect(),
            min,
            max,
            volume: if flat { 0.0 } else { volume },
        });
    }

    /// Adds `patches` through the current transform.
    fn add_patches(&mut self, patches: &[Patch]) -> mlua::Result<()> {
        for patch in patches {
            self.mesh
                .push_patch(patch, &self.transform, self.color)
                .map_err(mlua::Error::external)?;
        }
        Ok(())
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

/// Right, up and back axes of an orbit camera, as the view places it.
fn camera_axes(key: &CameraKey) -> [DVec3; 3] {
    let (sy, cy) = key.yaw.sin_cos();
    let (sp, cp) = (-key.pitch).sin_cos();
    [
        DVec3::new(cy, 0.0, -sy),
        DVec3::new(sy * sp, cp, cy * sp),
        DVec3::new(sy * cp, -sp, cy * cp),
    ]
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
        methods.add_method_mut("transform", transform);
        methods.add_function("surface", surface);
        methods.add_method_mut("sphere", sphere);
        methods.add_method_mut("torus", torus);
        solids::add_methods(methods);
        annotations::add_methods(methods);
        drawing::add_methods(methods);
        methods.add_meta_method(MetaMethod::ToString, |_, _, ()| Ok("Pass"));
    }
}

fn error(method: &str, message: impl std::fmt::Display) -> mlua::Error {
    mlua::Error::runtime(format!("pl:{method}: {message}"))
}

fn finite(method: &str, values: &[f64]) -> mlua::Result<()> {
    if values.iter().all(|v| v.is_finite()) {
        Ok(())
    } else {
        Err(error(method, "arguments must be finite numbers"))
    }
}

/// `n` as a `0xRRGGBB` colour, if it is one.
fn hex_color(n: f64) -> Option<u32> {
    (n.fract() == 0.0 && (0.0..=f64::from(0xff_ff_ffu32)).contains(&n)).then_some(n as u32)
}

/// @brief Sets the colour of what is drawn next.
///
/// Takes red, green, blue and optional alpha components from 0 to 1, or a
/// single `0xRRGGBB` number optionally followed by alpha. The colour starts
/// out white at the beginning of every frame.
///
/// @lua pl:setColor(r, g, b, a)
/// @param r `number` Red, or the whole colour as `0xRRGGBB` when `b` is omitted.
/// @param g `number?` Green; alpha when `r` is a hex colour.
/// @param b `number?` Blue.
/// @param a `number?` Alpha, 1 by default.
/// @code{.lua}
/// pl:setColor(0xa6e22e)
/// pl:setColor(1, 0.4, 0.2)
/// pl:setColor(0x66d9ef, 0.5)
/// @endcode
fn set_color(
    _: &Lua,
    pass: &mut Pass,
    (r, g, b, a): (f64, Option<f64>, Option<f64>, Option<f64>),
) -> mlua::Result<()> {
    let color = match (g, b) {
        (alpha, None) => {
            let Some(hex) = hex_color(r) else {
                return Err(error(
                    "setColor",
                    "a single colour must be a 0xRRGGBB number",
                ));
            };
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

/// @brief Saves the current transform (and clip) on a stack.
///
/// Pair every `push` with a `pop`. The stack holds up to 64 transforms.
///
/// @lua pl:push()
/// @code{.lua}
/// pl:push()
/// pl:translate(2, 0, 0)
/// pl:sphere(0, 0, 0, 0.5)
/// pl:pop()
/// @endcode
fn push(_: &Lua, pass: &mut Pass, _: ()) -> mlua::Result<()> {
    if pass.stack.len() >= MAX_DEPTH {
        return Err(error(
            "push",
            format!("the transform stack is full ({MAX_DEPTH} entries)"),
        ));
    }
    pass.stack.push((pass.transform, pass.clips.len()));
    Ok(())
}

/// @brief Restores the transform saved by the matching `pl:push`.
///
/// Clip rectangles set since that `push` end too.
///
/// @lua pl:pop()
fn pop(_: &Lua, pass: &mut Pass, _: ()) -> mlua::Result<()> {
    let (transform, clips) = pass
        .stack
        .pop()
        .ok_or_else(|| error("pop", "no matching pl:push"))?;
    pass.transform = transform;
    pass.clips.truncate(clips);
    Ok(())
}

/// @brief Resets the transform to the identity.
///
/// The saved stack is left alone.
///
/// @lua pl:origin()
fn origin(_: &Lua, pass: &mut Pass, _: ()) -> mlua::Result<()> {
    pass.transform = DMat4::IDENTITY;
    Ok(())
}

/// @brief Moves what is drawn next.
///
/// @lua pl:translate(x, y, z)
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
/// @lua pl:rotate(angle, ax, ay, az)
/// @param angle `number` Radians, counter-clockwise looking down the axis.
/// @param ax `number?` Axis x; the axis defaults to `0, 1, 0` (up).
/// @param ay `number?` Axis y.
/// @param az `number?` Axis z.
/// @code{.lua}
/// pl:rotate(math.pi / 2, 1, 0, 0)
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
/// @lua pl:scale(x, y, z)
/// @param x `number` Factor along x.
/// @param y `number?` Factor along y, `x` by default.
/// @param z `number?` Factor along z, `x` by default.
/// @code{.lua}
/// pl:scale(1, 0.6, 1) -- squash vertically
/// @endcode
fn scale(_: &Lua, pass: &mut Pass, (x, y, z): (f64, Option<f64>, Option<f64>)) -> mlua::Result<()> {
    let factor = DVec3::new(x, y.unwrap_or(x), z.unwrap_or(x));
    finite("scale", &factor.to_array())?;
    pass.transform *= DMat4::from_scale(factor);
    Ok(())
}

/// @brief Applies a matrix to what is drawn next.
///
/// A 4x4 matrix acts on column vectors `(x, y, z, 1)`, so its last column
/// holds the translation; a 3x3 matrix is a linear map (rotation, scale,
/// shear). Like `pl:translate`, it composes with the current transform.
///
/// @lua pl:transform(M)
/// @param M `Matrix|number[][]` A 4x4 or 3x3 matrix, or a table of its rows.
/// @code{.lua}
/// local shear = mat.eye(4)
/// shear:set(1, 2, 0.5) -- x += 0.5 y
/// pl:transform(shear)
/// @endcode
fn transform(_: &Lua, pass: &mut Pass, m: Value) -> mlua::Result<()> {
    let m = to_mat(&m).map_err(|e| error("transform", e))?;
    let (rows, cols) = (m.nrows(), m.ncols());
    let at = |i: usize, j: usize| m[(i, j)];
    let matrix = match (rows, cols) {
        (4, 4) => {
            DMat4::from_cols_array_2d(&std::array::from_fn(|j| std::array::from_fn(|i| at(i, j))))
        }
        (3, 3) => DMat4::from_mat3(DMat3::from_cols_array_2d(&std::array::from_fn(|j| {
            std::array::from_fn(|i| at(i, j))
        }))),
        _ => {
            return Err(error(
                "transform",
                format!("expected a 4x4 or 3x3 matrix, got {rows}x{cols}"),
            ));
        }
    };
    finite("transform", &matrix.to_cols_array())?;
    pass.transform *= matrix;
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
/// default), `segments = { nu, nv }` (`t.surface.segments` by default),
/// `name`, shown on hover and by automatic annotations, and `color`, a
/// function `(u, v, x, y, z)` giving each vertex its colour (`0xRRGGBB`,
/// `'#rrggbb'`, `{ r, g, b, a }` or `r, g, b, a` as numbers from 0 to 1),
/// blended across the faces; hex colours keep the current opacity.
///
/// @lua pl:surface(fn, opts)
/// @param fn `fun(u: number, v: number): number, number, number` Maps parameters to a point.
/// @param opts `table?` Ranges and tessellation.
/// @code{.lua}
/// -- An ellipsoid, coloured by height
/// pl:surface(function(u, v)
///   return 1.5 * math.sin(v) * math.cos(u), math.cos(v), math.sin(v) * math.sin(u)
/// end, { u = { 0, 2 * math.pi }, v = { 0, math.pi },
///   color = function(u, v, x, y, z) return (y + 1) / 2, 0.3, 1 - (y + 1) / 2 end })
/// @endcode
fn surface(_: &Lua, (this, f, opts): (AnyUserData, Function, Option<Table>)) -> mlua::Result<()> {
    let (u0, u1) = range(opts.as_ref(), "u")?;
    let (v0, v1) = range(opts.as_ref(), "v")?;
    let segments = segments(opts.as_ref())?;
    let name = name_option("surface", opts.as_ref())?;
    let color_fn = match opts.as_ref().map(|o| o.get::<Value>("color")).transpose()? {
        None | Some(Value::Nil) => None,
        Some(Value::Function(f)) => Some(f),
        Some(other) => {
            return Err(error(
                "surface",
                format!("opts.color must be a function, got {}", other.type_name()),
            ));
        }
    };
    let (grid, transform, mut points, base_color) = {
        let mut pass = this.borrow_mut::<Pass>()?;
        (
            segments.unwrap_or(pass.segments),
            pass.transform,
            std::mem::take(&mut pass.points),
            pass.color,
        )
    };
    points.clear();
    points.reserve(grid.vertex_count());
    let mut colors = Vec::new();
    let evaluated = (|| {
        for k in 0..grid.vertex_count() {
            let (s, t) = grid.uv(k);
            let (u, v) = (u0 + (u1 - u0) * s, v0 + (v1 - v0) * t);
            let (x, y, z) = f.call::<(Value, Value, Value)>((u, v))?;
            match (as_number(&x), as_number(&y), as_number(&z)) {
                (Some(x), Some(y), Some(z)) if x.is_finite() && y.is_finite() && z.is_finite() => {
                    points.push(transform.transform_point3(DVec3::new(x, y, z)));
                    if let Some(color_fn) = &color_fn {
                        colors.push(vertex_color(color_fn, (u, v, x, y, z), base_color)?);
                    }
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
    let mark = pass.mark();
    let base = pass.mesh.vertex_count();
    let result = evaluated.and_then(|()| {
        pass.tessellator
            .add(grid, &points, pass.color, &mut pass.mesh)
            .map_err(mlua::Error::external)
    });
    if result.is_ok() && !colors.is_empty() {
        pass.mesh.colors[base..].copy_from_slice(&colors);
    }
    pass.points = points;
    result?;
    pass.record(mark, "surface", name, &[], false);
    Ok(())
}

/// A vertex's colour from the `color` option of `pl:surface`.
fn vertex_color(
    f: &Function,
    args: (f64, f64, f64, f64, f64),
    base: [f32; 4],
) -> mlua::Result<[f32; 4]> {
    let values = f.call::<mlua::MultiValue>(args)?;
    let numbers: Vec<Option<f64>> = values.iter().take(4).map(as_number).collect();
    let color = match numbers.as_slice() {
        [Some(r), Some(g), Some(b), rest @ ..] => {
            let a = match rest {
                [Some(a)] => *a,
                _ => f64::from(base[3]),
            };
            [*r as f32, *g as f32, *b as f32, a as f32]
        }
        _ => {
            let first = values.into_iter().next().unwrap_or(Value::Nil);
            match drawing::color_value("surface", "color", &first)? {
                Some([r, g, b, a]) if matches!(first, Value::Table(_)) => [r, g, b, a],
                Some([r, g, b, _]) => [r, g, b, base[3]],
                None => base,
            }
        }
    };
    finite("surface", &color.map(f64::from))?;
    Ok(color)
}

/// The `name` field of a shape's options.
fn name_option(method: &str, opts: Option<&Table>) -> mlua::Result<Option<String>> {
    let Some(opts) = opts else { return Ok(None) };
    match opts.get::<Value>("name")? {
        Value::Nil => Ok(None),
        Value::String(s) => Ok(Some(s.to_str()?.to_owned())),
        other => Err(error(
            method,
            format!("opts.name must be a string, got {}", other.type_name()),
        )),
    }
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
        Value::Table(t) => match (segment_count(&t.get(1)?), segment_count(&t.get(2)?)) {
            (Some(nu), Some(nv)) => Ok(Some(Grid { nu, nv })),
            _ => Err(invalid()),
        },
        _ => Err(invalid()),
    }
}

/// @brief Draws a sphere.
///
/// Its poles lie on the y axis; `u` runs around it and `v` from the top pole
/// to the bottom one. Tessellated with `t.surface.segments`. Like every
/// shape it takes an optional `{ name = '...' }`, shown on hover and by
/// automatic annotations.
///
/// @lua pl:sphere(x, y, z, radius, opts)
/// @param x `number` Centre x.
/// @param y `number` Centre y.
/// @param z `number` Centre z.
/// @param radius `number` Radius.
/// @param opts `table?` `{ name = string }`.
/// @code{.lua}
/// pl:sphere(0, 1, 0, 0.5, { name = 'head' })
/// @endcode
fn sphere(
    _: &Lua,
    pass: &mut Pass,
    (x, y, z, radius, opts): (f64, f64, f64, f64, Option<Table>),
) -> mlua::Result<()> {
    finite("sphere", &[x, y, z, radius])?;
    let name = name_option("sphere", opts.as_ref())?;
    let centre = DVec3::new(x, y, z);
    let mark = pass.mark();
    pass.add(pass.segments, |u, v| centre + shapes::sphere(radius, u, v))?;
    pass.record(mark, "sphere", name, &[("r", radius)], false);
    Ok(())
}

/// @brief Draws a torus lying in the xz plane.
///
/// `u` runs around the ring and `v` around the tube. Its volume is
/// `2 pi^2 R r^2` for ring radius `R` and tube radius `r`. Tessellated with
/// `t.surface.segments`.
///
/// @lua pl:torus(x, y, z, radius, thickness, opts)
/// @param x `number` Centre x.
/// @param y `number` Centre y.
/// @param z `number` Centre z.
/// @param radius `number` Ring radius, from the centre to the middle of the tube.
/// @param thickness `number` Tube radius.
/// @param opts `table?` `{ name = string }`.
/// @code{.lua}
/// pl:torus(0, 0, 0, 1.2, 0.4)
/// @endcode
fn torus(
    _: &Lua,
    pass: &mut Pass,
    (x, y, z, radius, thickness, opts): (f64, f64, f64, f64, f64, Option<Table>),
) -> mlua::Result<()> {
    finite("torus", &[x, y, z, radius, thickness])?;
    let name = name_option("torus", opts.as_ref())?;
    let centre = DVec3::new(x, y, z);
    let mark = pass.mark();
    pass.add(pass.segments, |u, v| {
        centre + shapes::torus(radius, thickness, u, v)
    })?;
    pass.record(
        mark,
        "torus",
        name,
        &[("R", radius), ("r", thickness)],
        false,
    );
    Ok(())
}
