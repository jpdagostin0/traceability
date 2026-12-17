//! Annotations recorded by the pass: labels, strokes and callouts.

use glam::{DMat3, DVec3};
use mlua::{Lua, Table, UserDataMethods, Value};

use super::{MAX_LABELS, Pass, error, finite};
use crate::config::as_number;
use crate::frame::{Callout, Label, Stroke};

pub(crate) use crate::annotate::AutoOptions;

/// Most stroke points one frame may hold.
const MAX_STROKE_POINTS: usize = 1 << 20;
/// The pen of the viewport's drawing tool.
const DEFAULT_STROKE: (&str, f32) = ("#f92672", 8.0);

pub(super) fn add_methods<M: UserDataMethods<Pass>>(methods: &mut M) {
    methods.add_method_mut("label", label);
    methods.add_method_mut("stroke", stroke);
    methods.add_method_mut("callout", callout);
    methods.add_method_mut("autoAnnotate", auto_annotate);
}

/// A colour option as `#rrggbb`: a `0xRRGGBB` number or such a string.
fn color(method: &str, opts: Option<&Table>) -> mlua::Result<Option<String>> {
    let Some(opts) = opts else { return Ok(None) };
    let value = opts.get::<Value>("color")?;
    if value.is_nil() {
        return Ok(None);
    }
    if let Some(n) = as_number(&value)
        && n.fract() == 0.0
        && (0.0..=f64::from(0xff_ff_ffu32)).contains(&n)
    {
        return Ok(Some(format!("#{:06x}", n as u32)));
    }
    if let Value::String(s) = &value {
        let s = s.to_str()?;
        let hex = s.strip_prefix('#').unwrap_or("");
        if hex.len() == 6 && hex.bytes().all(|b| b.is_ascii_hexdigit()) {
            return Ok(Some(s.to_ascii_lowercase()));
        }
    }
    Err(error(method, "opts.color must be 0xRRGGBB or '#rrggbb'"))
}

fn number_option(method: &str, opts: Option<&Table>, key: &str) -> mlua::Result<Option<f64>> {
    let Some(opts) = opts else { return Ok(None) };
    match opts.get::<Value>(key)? {
        Value::Nil => Ok(None),
        value => match as_number(&value) {
            Some(n) if n.is_finite() => Ok(Some(n)),
            _ => Err(error(method, format!("opts.{key} must be a finite number"))),
        },
    }
}

fn full(method: &str, len: usize) -> mlua::Result<()> {
    match len < MAX_LABELS {
        true => Ok(()),
        false => Err(error(
            method,
            format!("a frame holds at most {MAX_LABELS} of these"),
        )),
    }
}

/// @brief Pins an annotation to the surface.
///
/// The position is in UV space, `v` running from top to bottom, so the label
/// stays on the same spot as the surface deforms. Text between dollar signs
/// is typeset as TeX. Labels placed with the viewport's label tool are
/// written as this call into `pipeline.annotate`.
///
/// @lua pl:label(u, v, text, opts)
/// @param u `number` Horizontal position, 0 to 1.
/// @param v `number` Vertical position, 0 to 1.
/// @param text `string` Label text with inline TeX.
/// @param opts `table?` `{ color = 0xRRGGBB }` for the border.
/// @code{.lua}
/// pl:label(0.25, 0.5, '$V = 2\\pi^2 R r^2$')
/// pl:label(0.6, 0.3, 'seam', { color = 0xf92672 })
/// @endcode
fn label(
    _: &Lua,
    pass: &mut Pass,
    (u, v, text, opts): (f64, f64, String, Option<Table>),
) -> mlua::Result<()> {
    finite("label", &[u, v])?;
    full("label", pass.labels.len())?;
    let color = color("label", opts.as_ref())?;
    pass.labels.push(Label {
        u: u as f32,
        v: v as f32,
        text,
        color,
    });
    Ok(())
}

/// @brief Draws a freehand line on the surface.
///
/// `points` holds `u, v` pairs in UV space like `pl:label`; neighbours
/// further apart than a quarter of the texture are not joined. Strokes
/// drawn with the viewport's pen are written as this call into
/// `pipeline.annotate`.
///
/// @lua pl:stroke(points, opts)
/// @param points `number[]` `{ u1, v1, u2, v2, ... }`.
/// @param opts `table?` `{ color = 0xRRGGBB, width = pixels }`, pink and 8 by default.
/// @code{.lua}
/// pl:stroke({ 0.1, 0.5, 0.2, 0.45, 0.3, 0.5 }, { color = 0xa6e22e, width = 4 })
/// @endcode
fn stroke(_: &Lua, pass: &mut Pass, (points, opts): (Table, Option<Table>)) -> mlua::Result<()> {
    full("stroke", pass.strokes.len())?;
    let mut uv = Vec::with_capacity(points.raw_len());
    for value in points.sequence_values::<Value>() {
        match as_number(&value?) {
            Some(n) if n.is_finite() => uv.push(n as f32),
            _ => return Err(error("stroke", "points must be finite numbers")),
        }
    }
    if uv.len() < 2 || uv.len() % 2 != 0 {
        return Err(error("stroke", "points must hold u, v pairs"));
    }
    if pass.stroke_points + uv.len() > MAX_STROKE_POINTS {
        return Err(error("stroke", "too many stroke points in one frame"));
    }
    let width = number_option("stroke", opts.as_ref(), "width")?.unwrap_or(DEFAULT_STROKE.1.into());
    if width <= 0.0 {
        return Err(error("stroke", "opts.width must be positive"));
    }
    let color = color("stroke", opts.as_ref())?.unwrap_or_else(|| DEFAULT_STROKE.0.to_owned());
    pass.stroke_points += uv.len();
    pass.strokes.push(Stroke {
        color,
        width: width as f32,
        points: uv,
    });
    Ok(())
}

/// @brief Floats a label beside the model.
///
/// The text faces the camera and is joined to the anchor point by a leader
/// line; it follows the current transform. `$...$` is typeset as TeX.
/// Without `offset` the text sits up and to the right of the anchor on
/// screen.
///
/// @lua pl:callout(x, y, z, text, opts)
/// @param x `number` Anchor x.
/// @param y `number` Anchor y.
/// @param z `number` Anchor z.
/// @param text `string` Text with inline TeX.
/// @param opts `table?` `{ offset = { dx, dy, dz }, color = 0xRRGGBB }`.
/// @code{.lua}
/// pl:callout(1.2, 0, 0, 'outer equator', { offset = { 0.6, 0.4, 0 } })
/// @endcode
fn callout(
    _: &Lua,
    pass: &mut Pass,
    (x, y, z, text, opts): (f64, f64, f64, String, Option<Table>),
) -> mlua::Result<()> {
    finite("callout", &[x, y, z])?;
    full("callout", pass.callouts.len())?;
    let offset = match opts
        .as_ref()
        .map(|o| o.get::<Value>("offset"))
        .transpose()?
    {
        None | Some(Value::Nil) => None,
        Some(Value::Table(t)) => {
            let get = |i| as_number(&t.get::<Value>(i).unwrap_or(Value::Nil)).unwrap_or(0.0);
            let offset = DVec3::new(get(1), get(2), get(3));
            finite("callout", &offset.to_array())?;
            Some(DMat3::from_mat4(pass.transform) * offset)
        }
        Some(_) => return Err(error("callout", "opts.offset must be { dx, dy, dz }")),
    };
    let color = color("callout", opts.as_ref())?;
    let anchor = pass.transform.transform_point3(DVec3::new(x, y, z));
    pass.callouts.push(Callout {
        anchor: anchor.as_vec3().to_array(),
        offset: offset.map(|o| o.as_vec3().to_array()),
        text,
        color,
        auto: false,
    });
    Ok(())
}

/// @brief Labels the shapes of this frame automatically.
///
/// Adds a callout per shape with its name and key dimensions (largest
/// shapes first, at most `limit`), and one with the total volume. Units
/// come from `unit`, or else the first track's unit (`u³` gives `u`).
/// `t.annotations.auto = true` does the same for every frame; pass `false`
/// to turn that off for this frame. Options left out take their values
/// from `t.annotations`.
///
/// @lua pl:autoAnnotate(opts)
/// @param opts `table|boolean?` `{ limit = 6, volume = true, bounds = false, unit = '' }`, or `false`.
/// @code{.lua}
/// pl:autoAnnotate({ bounds = true, unit = 'cm' })
/// @endcode
fn auto_annotate(_: &Lua, pass: &mut Pass, opts: Option<Value>) -> mlua::Result<()> {
    pass.auto = match opts {
        Some(Value::Boolean(false)) => Some(None),
        None | Some(Value::Nil) | Some(Value::Boolean(true)) => {
            Some(Some(pass.auto_defaults.clone()))
        }
        Some(Value::Table(t)) => Some(Some(auto_options(
            "pl:autoAnnotate: opts",
            &t,
            pass.auto_defaults.clone(),
        )?)),
        Some(other) => {
            return Err(error(
                "autoAnnotate",
                format!("expected a table or boolean, got {}", other.type_name()),
            ));
        }
    };
    Ok(())
}

/// Reads `limit`, `volume`, `bounds` and `unit` from `t` over `options`;
/// errors name the fields `<prefix>.<key>`.
pub(crate) fn auto_options(
    prefix: &str,
    t: &Table,
    mut options: AutoOptions,
) -> mlua::Result<AutoOptions> {
    let fail = |key: &str, expected: &str| {
        mlua::Error::runtime(format!("{prefix}.{key} must be {expected}"))
    };
    match as_number(&t.get::<Value>("limit")?) {
        None if t.get::<Value>("limit")?.is_nil() => {}
        Some(n) if n.fract() == 0.0 && (0.0..=100.0).contains(&n) => options.limit = n as u32,
        _ => return Err(fail("limit", "an integer from 0 to 100")),
    }
    for (key, slot) in [
        ("volume", &mut options.volume),
        ("bounds", &mut options.bounds),
    ] {
        match t.get::<Value>(key)? {
            Value::Nil => {}
            Value::Boolean(b) => *slot = b,
            _ => return Err(fail(key, "a boolean")),
        }
    }
    match t.get::<Value>("unit")? {
        Value::Nil => {}
        Value::String(s) => options.unit = s.to_str()?.to_owned(),
        _ => return Err(fail("unit", "a string")),
    }
    Ok(options)
}
