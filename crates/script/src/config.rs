//! @luamodule Config
//!
//! The table `pipeline.conf(t)` receives. It arrives filled with the defaults
//! below; set the fields you want to change.

use std::f64::consts::FRAC_PI_2;

use mlua::{Lua, Table, Value};

use crate::annotate::AutoOptions;
use crate::error::{CHUNK, ScriptError};
use crate::mesh::{Grid, MAX_SEGMENTS};

mod params;
mod sections;
mod view;

pub use params::{Param, ParamKind, ParamValue};
pub use sections::Section;
pub use view::{Projection, Shading, ViewOptions};

/// An orbit camera pinned at a time on the timeline (`t.camera`).
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct CameraKey {
    /// Seconds from the start of the timeline.
    pub time: f64,
    /// The point the camera looks at.
    pub focus: [f64; 3],
    /// Turn about the world `y` axis in radians.
    pub yaw: f64,
    /// Tilt up from the horizon in radians, within plus or minus pi/2.
    pub pitch: f64,
    /// Distance from `focus`.
    pub radius: f64,
}

/// Script settings gathered by `pipeline.conf`.
#[derive(Clone, Debug, PartialEq)]
pub struct Config {
    /// @brief Name of the model.
    ///
    /// Shown in the playground and used to name exported files.
    ///
    /// @lua Config.title
    /// @return `string` Defaults to `'Untitled'`.
    pub title: String,

    /// @brief What the scene shows, in a sentence or two.
    ///
    /// The text alternative of the render: screen readers announce it with
    /// the title, and embeds carry it into their snippets. Describe what is
    /// on screen and what changes over time, not how the script builds it.
    ///
    /// @lua Config.description
    /// @return `string` Defaults to `''`.
    pub description: String,

    /// @brief Length of the timeline in seconds.
    ///
    /// @lua Config.timeline.duration
    /// @return `number` Defaults to `10`.
    pub duration: f64,

    /// @brief Playback rate in frames per second.
    ///
    /// @lua Config.timeline.fps
    /// @return `number` Defaults to `30`.
    pub fps: f64,

    /// @brief Whether playback starts over at the end of the timeline.
    ///
    /// @lua Config.timeline.loop
    /// @return `boolean` Defaults to `true`.
    pub looping: bool,

    /// @brief Named sections of the timeline, shown as ticks on its bar.
    ///
    /// A list of `{ time = 95, name = 'Unwrapping the rings' }` (seconds),
    /// optionally with `source`: the time in the adapted video where the
    /// section starts, which caption retiming tools read. Long scenes use
    /// them so viewers can find their way; manim scenes set them with
    /// `scene:section(name)`.
    ///
    /// @lua Config.timeline.sections
    /// @return `table[]` Defaults to `{}`, sorted by time when read.
    pub sections: Vec<Section>,

    /// @brief Default tessellation of surfaces as `{ nu, nv }` quads.
    ///
    /// Used by `pl:sphere`, `pl:torus` and `pl:surface` without
    /// `segments`. Each count is between 1 and 1024.
    ///
    /// @lua Config.surface.segments
    /// @return `integer[]` Defaults to `{ 64, 32 }`.
    pub segments: Grid,

    /// @brief Labels every frame's shapes automatically.
    ///
    /// Each shape gets a callout with its name and key dimensions, plus one
    /// for the total volume, as `pl:autoAnnotate` adds them; the other
    /// `t.annotations` fields tune it.
    ///
    /// @lua Config.annotations.auto
    /// @return `boolean` Defaults to `false`.
    pub auto_annotate: bool,

    /// Options of automatic annotation (`t.annotations`).
    pub annotations: AutoOptions,

    /// @brief Camera keyframes the view follows during playback.
    ///
    /// A list of poses such as
    /// `{ time = 1.5, focus = { 0, 0, 0 }, yaw = 0.6, pitch = 0.45, radius = 6 }`:
    /// `time` in seconds, `yaw` and `pitch` in radians (`pitch` within
    /// plus or minus pi/2), `radius` positive, `focus` optional (the origin).
    /// While the timeline plays or is scrubbed, the camera follows a smooth
    /// spline through them (yaw the short way round); video export and `\pview`
    /// figures without camera keys use the same path. The playground's
    /// Camera menu writes them with "Add Position to Timeline".
    ///
    /// @lua Config.camera
    /// @return `table[]` Defaults to `{}`, sorted by time when read.
    pub camera: Vec<CameraKey>,

    /// @brief How the view shows the scene.
    ///
    /// Fields: `projection` (`'perspective'` or `'orthographic'`; an
    /// orthographic camera shows what a perspective one shows at its focus),
    /// `orbit` (`false` keeps pan and zoom but stops dragging from turning
    /// the camera, which then faces down `-z` unless `t.camera` says
    /// otherwise), `grid` (the ground grid), `background` (`0xRRGGBB`
    /// replacing the theme's), `shading` (`'lit'`, or `'flat'`: unlit
    /// colours drawn in order, later over earlier, like a 2D canvas) and
    /// `frameAspect` (width / height of a frame the camera keeps whole: the
    /// camera frames its height, and a canvas narrower than the frame shows
    /// more above and below instead of cropping the sides).
    /// `t.view = '2d'` sets an orthographic, unorbitable, gridless, flat
    /// view for diagrams; `'3d'` restores the defaults.
    ///
    /// @lua Config.view
    /// @return `table|string` Defaults to `{ projection = 'perspective', orbit = true, grid = true, shading = 'lit' }`.
    pub view: ViewOptions,

    /// @brief Scene parameters the page shows as sliders, checkboxes and choices.
    ///
    /// A list, in the order the controls appear, of one table per
    /// parameter whose first element is its name:
    /// `{ 'r', label = 'Radius', min = 0.5, max = 2, step = 0.1, default = 1 }`
    /// is a number (a slider; `step` defaults to a hundredth of the range,
    /// `default` to `min`), `{ 'normals', default = true }` a boolean (a
    /// checkbox) and `{ 'mode', choices = { 'wire', 'solid' }, default = 'solid' }`
    /// a choice (`default` to the first). `label` is shown instead of the
    /// name. Scripts read the values from `pipeline.params`; changing one on
    /// the page evaluates the frame again without reloading the script.
    ///
    /// @lua Config.params
    /// @return `table[]` Defaults to `{}`.
    pub params: Vec<Param>,
}

impl Default for Config {
    fn default() -> Config {
        Config {
            title: "Untitled".to_owned(),
            description: String::new(),
            duration: 10.0,
            fps: 30.0,
            looping: true,
            sections: Vec::new(),
            segments: Grid::DEFAULT,
            auto_annotate: false,
            annotations: AutoOptions::default(),
            camera: Vec::new(),
            view: ViewOptions::default(),
            params: Vec::new(),
        }
    }
}

impl Config {
    /// A Lua table holding these settings, in the shape `pipeline.conf` sees.
    pub(crate) fn to_table(&self, lua: &Lua) -> mlua::Result<Table> {
        let timeline = lua.create_table()?;
        timeline.set("duration", self.duration)?;
        timeline.set("fps", self.fps)?;
        timeline.set("loop", self.looping)?;
        timeline.set("sections", sections::to_table(lua, &self.sections)?)?;
        let surface = lua.create_table()?;
        surface.set(
            "segments",
            lua.create_sequence_from([self.segments.nu, self.segments.nv])?,
        )?;
        let annotations = lua.create_table()?;
        annotations.set("auto", self.auto_annotate)?;
        annotations.set("limit", self.annotations.limit)?;
        annotations.set("volume", self.annotations.volume)?;
        annotations.set("bounds", self.annotations.bounds)?;
        annotations.set("unit", self.annotations.unit.as_str())?;
        let t = lua.create_table()?;
        t.set("title", self.title.as_str())?;
        t.set("description", self.description.as_str())?;
        t.set("timeline", timeline)?;
        t.set("surface", surface)?;
        t.set("annotations", annotations)?;
        let camera = self
            .camera
            .iter()
            .map(|key| key.to_table(lua))
            .collect::<mlua::Result<Vec<_>>>()?;
        t.set("camera", lua.create_sequence_from(camera)?)?;
        t.set("view", self.view.to_table(lua)?)?;
        t.set("params", params::to_table(lua, &self.params)?)?;
        Ok(t)
    }

    /// Reads back a table produced by [`Config::to_table`], validating every field.
    pub(crate) fn from_table(t: &Table) -> mlua::Result<Config> {
        let timeline: Table = field(t.get("timeline")?, "t.timeline", "table")?;
        let surface: Table = field(t.get("surface")?, "t.surface", "table")?;
        let segments: Table = field(surface.get("segments")?, "t.surface.segments", "table")?;
        let title = match t.get::<Value>("title")? {
            Value::String(s) => s.to_str()?.to_owned(),
            other => return Err(invalid("t.title", "a string", &other)),
        };
        let description = match t.get::<Value>("description")? {
            Value::String(s) => s.to_str()?.trim().to_owned(),
            other => return Err(invalid("t.description", "a string", &other)),
        };
        let duration = positive(timeline.get("duration")?, "t.timeline.duration")?;
        let fps = positive(timeline.get("fps")?, "t.timeline.fps")?;
        let looping = match timeline.get::<Value>("loop")? {
            Value::Boolean(b) => b,
            other => return Err(invalid("t.timeline.loop", "a boolean", &other)),
        };
        let sections = sections::read(timeline.get("sections")?)?;
        let count = |value: Value| {
            segment_count(&value).ok_or_else(|| {
                invalid(
                    "t.surface.segments",
                    &format!("two integers from 1 to {MAX_SEGMENTS}"),
                    &value,
                )
            })
        };
        let segments = Grid {
            nu: count(segments.get(1)?)?,
            nv: count(segments.get(2)?)?,
        };
        let annotations: Table = field(t.get("annotations")?, "t.annotations", "table")?;
        let auto_annotate = match annotations.get::<Value>("auto")? {
            Value::Boolean(b) => b,
            other => return Err(invalid("t.annotations.auto", "a boolean", &other)),
        };
        let options =
            crate::api::auto_options("t.annotations", &annotations, AutoOptions::default())?;
        Ok(Config {
            title,
            description,
            duration,
            fps,
            looping,
            sections,
            segments,
            auto_annotate,
            annotations: options,
            camera: camera_keys(t)?,
            view: ViewOptions::from_value(t.get("view")?)?,
            params: params::read(t.get("params")?)?,
        })
    }
}

impl CameraKey {
    fn to_table(self, lua: &Lua) -> mlua::Result<Table> {
        let t = lua.create_table()?;
        t.set("time", self.time)?;
        t.set("focus", lua.create_sequence_from(self.focus)?)?;
        t.set("yaw", self.yaw)?;
        t.set("pitch", self.pitch)?;
        t.set("radius", self.radius)?;
        Ok(t)
    }

    fn from_table(t: &Table, name: &str) -> mlua::Result<CameraKey> {
        let number = |key: &str| -> mlua::Result<(f64, Value)> {
            let value: Value = t.get(key)?;
            match as_number(&value) {
                Some(n) if n.is_finite() => Ok((n, value)),
                _ => Err(invalid(&format!("{name}.{key}"), "a finite number", &value)),
            }
        };
        let (time, value) = number("time")?;
        if time < 0.0 {
            return Err(invalid(&format!("{name}.time"), "at least 0", &value));
        }
        let (yaw, _) = number("yaw")?;
        let (pitch, value) = number("pitch")?;
        if pitch.abs() > FRAC_PI_2 + 1e-9 {
            return Err(invalid(
                &format!("{name}.pitch"),
                "between -pi/2 and pi/2",
                &value,
            ));
        }
        let (radius, value) = number("radius")?;
        if radius <= 0.0 {
            return Err(invalid(
                &format!("{name}.radius"),
                "a positive number",
                &value,
            ));
        }
        let focus = match t.get::<Value>("focus")? {
            Value::Nil => [0.0; 3],
            value => point(&value)
                .ok_or_else(|| invalid(&format!("{name}.focus"), "three finite numbers", &value))?,
        };
        Ok(CameraKey {
            time,
            focus,
            yaw,
            pitch,
            radius,
        })
    }
}

/// `t.camera`, validated and sorted by time; ties keep their order.
fn camera_keys(t: &Table) -> mlua::Result<Vec<CameraKey>> {
    let list = field(t.get("camera")?, "t.camera", "table")?;
    let mut keys = list
        .sequence_values::<Value>()
        .enumerate()
        .map(|(i, entry)| {
            let name = format!("t.camera[{}]", i + 1);
            CameraKey::from_table(&field(entry?, &name, "table")?, &name)
        })
        .collect::<mlua::Result<Vec<_>>>()?;
    keys.sort_by(|a, b| a.time.total_cmp(&b.time));
    Ok(keys)
}

/// A `{ x, y, z }` table of finite numbers.
fn point(value: &Value) -> Option<[f64; 3]> {
    let Value::Table(t) = value else {
        return None;
    };
    let mut xyz = [0.0; 3];
    for (i, slot) in xyz.iter_mut().enumerate() {
        *slot = as_number(&t.get::<Value>(i + 1).ok()?).filter(|n| n.is_finite())?;
    }
    Some(xyz)
}

/// `error` from reading the config table, placed on the line that defines
/// `pipeline.conf` when it carries no line of its own, so the editor can
/// mark it.
pub(crate) fn conf_error(error: mlua::Error, pipeline: &Table) -> ScriptError {
    let mut error = ScriptError::from(error);
    if error.line.is_some() {
        return error;
    }
    let Ok(Value::Function(conf)) = pipeline.get::<Value>("conf") else {
        return error;
    };
    let info = conf.info();
    // A `pipeline.conf` from a required module has its lines in another file.
    if info.source.as_deref() != Some(&format!("={CHUNK}")) {
        return error;
    }
    if let Some(line) = info.line_defined.and_then(|l| u32::try_from(l).ok()) {
        error.message = format!("{CHUNK}:{line}: {}", error.message);
        error.line = Some(line);
    }
    error
}

/// A Lua number as `f64`, whichever way mlua represents it.
pub(crate) fn as_number(value: &Value) -> Option<f64> {
    match *value {
        Value::Integer(i) => Some(i as f64),
        Value::Number(n) => Some(n),
        _ => None,
    }
}

/// A Lua number that is a valid segment count, an integer from 1 to
/// [`MAX_SEGMENTS`].
pub(crate) fn segment_count(value: &Value) -> Option<u32> {
    as_number(value)
        .filter(|n| n.fract() == 0.0 && (1.0..=f64::from(MAX_SEGMENTS)).contains(n))
        .map(|n| n as u32)
}

fn field(value: Value, name: &str, kind: &str) -> mlua::Result<Table> {
    match value {
        Value::Table(t) => Ok(t),
        other => Err(invalid(name, &format!("a {kind}"), &other)),
    }
}

fn positive(value: Value, name: &str) -> mlua::Result<f64> {
    match as_number(&value) {
        Some(n) if n.is_finite() && n > 0.0 => Ok(n),
        _ => Err(invalid(name, "a positive number", &value)),
    }
}

fn invalid(name: &str, expected: &str, got: &Value) -> mlua::Error {
    let got = match got {
        Value::Nil => "nil".to_owned(),
        Value::Boolean(b) => b.to_string(),
        Value::Integer(i) => i.to_string(),
        Value::Number(n) => n.to_string(),
        other => other.type_name().to_owned(),
    };
    mlua::Error::runtime(format!("{name} must be {expected}, got {got}"))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn round_trips_the_defaults() {
        let lua = Lua::new();
        let t = Config::default().to_table(&lua).unwrap();
        assert_eq!(Config::from_table(&t).unwrap(), Config::default());
    }

    #[test]
    fn reads_changes() {
        let lua = Lua::new();
        let t = Config::default().to_table(&lua).unwrap();
        lua.load("local t = ... t.title = 'Hi' t.description = ' A ring. ' t.timeline.duration = 4 t.timeline.loop = false t.surface.segments = { 8, 4 }")
            .call::<()>(&t)
            .unwrap();
        let c = Config::from_table(&t).unwrap();
        assert_eq!(
            (
                c.title.as_str(),
                c.description.as_str(),
                c.duration,
                c.looping
            ),
            ("Hi", "A ring.", 4.0, false)
        );
        assert_eq!(c.segments, Grid::new(8, 4).unwrap());
    }

    #[test]
    fn rejects_bad_values() {
        let lua = Lua::new();
        for (code, needle) in [
            (
                "t.timeline.duration = 0",
                "t.timeline.duration must be a positive number, got 0",
            ),
            (
                "t.timeline.fps = 'fast'",
                "t.timeline.fps must be a positive number, got string",
            ),
            ("t.title = nil", "t.title must be a string, got nil"),
            ("t.description = 3", "t.description must be a string, got 3"),
            (
                "t.surface.segments = { 0, 4 }",
                "t.surface.segments must be two integers",
            ),
            ("t.surface.segments = { 2.5, 4 }", "t.surface.segments"),
            ("t.timeline = 3", "t.timeline must be a table"),
            ("t.camera = 1", "t.camera must be a table, got 1"),
            ("t.camera = { 5 }", "t.camera[1] must be a table, got 5"),
            (
                "t.camera = { { time = 0, yaw = 0, pitch = 0 } }",
                "t.camera[1].radius must be a finite number, got nil",
            ),
            (
                "t.camera = { { time = -1, yaw = 0, pitch = 0, radius = 1 } }",
                "t.camera[1].time must be at least 0, got -1",
            ),
            (
                "t.camera = { { time = 0, yaw = 0, pitch = 2, radius = 1 } }",
                "t.camera[1].pitch must be between -pi/2 and pi/2, got 2",
            ),
            (
                "t.camera = { { time = 0, yaw = 0, pitch = 0, radius = 0 } }",
                "t.camera[1].radius must be a positive number, got 0",
            ),
            ("t.view = 'flat'", "t.view must be '2d', '3d' or a table"),
            (
                "t.view.projection = 'fisheye'",
                "t.view.projection must be 'perspective' or 'orthographic'",
            ),
            ("t.view.grid = 1", "t.view.grid must be a boolean, got 1"),
            (
                "t.view.background = -1",
                "t.view.background must be a 0xRRGGBB number",
            ),
            (
                "t.camera = { { time = 0, yaw = 0, pitch = 0, radius = 1, focus = { 1, 2 } } }",
                "t.camera[1].focus must be three finite numbers, got table",
            ),
        ] {
            let t = Config::default().to_table(&lua).unwrap();
            lua.load(format!("local t = ... {code}"))
                .call::<()>(&t)
                .unwrap();
            let err = Config::from_table(&t).unwrap_err().to_string();
            assert!(err.contains(needle), "{code}: {err}");
        }
    }

    #[test]
    fn reads_the_view() {
        let lua = Lua::new();
        let t = Config::default().to_table(&lua).unwrap();
        lua.load("local t = ... t.view = '2d'")
            .call::<()>(&t)
            .unwrap();
        let c = Config::from_table(&t).unwrap();
        assert_eq!(c.view, ViewOptions::FLAT_2D);
        lua.load("local t = ... t.view = { projection = 'orthographic', background = 0x101010 }")
            .call::<()>(&t)
            .unwrap();
        let c = Config::from_table(&t).unwrap();
        assert_eq!(
            (c.view.projection, c.view.background, c.view.orbit),
            (Projection::Orthographic, Some(0x101010), true)
        );
        let again = Config::from_table(&c.to_table(&lua).unwrap()).unwrap();
        assert_eq!(again, c);
    }

    #[test]
    fn round_trips_params() {
        let lua = Lua::new();
        let t = Config::default().to_table(&lua).unwrap();
        lua.load(
            "local t = ... t.params = {
               { 'r', min = 0, max = 2, default = 1 }, { 'on', default = true },
               { 'mode', choices = { 'a', 'b' }, default = 'b' },
             }",
        )
        .call::<()>(&t)
        .unwrap();
        let c = Config::from_table(&t).unwrap();
        assert_eq!(c.params.len(), 3);
        let again = Config::from_table(&c.to_table(&lua).unwrap()).unwrap();
        assert_eq!(again, c);
    }

    #[test]
    fn reads_camera_keys_sorted() {
        let lua = Lua::new();
        let t = Config::default().to_table(&lua).unwrap();
        lua.load(
            "local t = ... t.camera = {
               { time = 2, focus = { 1, 2, 3 }, yaw = -0.5, pitch = 0.25, radius = 4 },
               { time = 0.5, yaw = 0.6, pitch = 0.45, radius = 6 },
             }",
        )
        .call::<()>(&t)
        .unwrap();
        let c = Config::from_table(&t).unwrap();
        assert_eq!(
            c.camera,
            vec![
                CameraKey {
                    time: 0.5,
                    focus: [0.0; 3],
                    yaw: 0.6,
                    pitch: 0.45,
                    radius: 6.0,
                },
                CameraKey {
                    time: 2.0,
                    focus: [1.0, 2.0, 3.0],
                    yaw: -0.5,
                    pitch: 0.25,
                    radius: 4.0,
                },
            ]
        );
        let again = Config::from_table(&c.to_table(&lua).unwrap()).unwrap();
        assert_eq!(again, c);
    }
}
