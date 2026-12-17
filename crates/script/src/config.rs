//! @luamodule Config
//!
//! The table `pipeline.conf(t)` receives. It arrives filled with the defaults
//! below; set the fields you want to change.

use mlua::{Lua, Table, Value};

use crate::annotate::AutoOptions;
use crate::mesh::{Grid, MAX_SEGMENTS};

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
}

impl Default for Config {
    fn default() -> Config {
        Config {
            title: "Untitled".to_owned(),
            duration: 10.0,
            fps: 30.0,
            looping: true,
            segments: Grid::DEFAULT,
            auto_annotate: false,
            annotations: AutoOptions::default(),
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
        t.set("timeline", timeline)?;
        t.set("surface", surface)?;
        t.set("annotations", annotations)?;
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
        let duration = positive(timeline.get("duration")?, "t.timeline.duration")?;
        let fps = positive(timeline.get("fps")?, "t.timeline.fps")?;
        let looping = match timeline.get::<Value>("loop")? {
            Value::Boolean(b) => b,
            other => return Err(invalid("t.timeline.loop", "a boolean", &other)),
        };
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
            duration,
            fps,
            looping,
            segments,
            auto_annotate,
            annotations: options,
        })
    }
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
        lua.load("local t = ... t.title = 'Hi' t.timeline.duration = 4 t.timeline.loop = false t.surface.segments = { 8, 4 }")
            .call::<()>(&t)
            .unwrap();
        let c = Config::from_table(&t).unwrap();
        assert_eq!(
            (c.title.as_str(), c.duration, c.looping),
            ("Hi", 4.0, false)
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
            (
                "t.surface.segments = { 0, 4 }",
                "t.surface.segments must be two integers",
            ),
            ("t.surface.segments = { 2.5, 4 }", "t.surface.segments"),
            ("t.timeline = 3", "t.timeline must be a table"),
        ] {
            let t = Config::default().to_table(&lua).unwrap();
            lua.load(format!("local t = ... {code}"))
                .call::<()>(&t)
                .unwrap();
            let err = Config::from_table(&t).unwrap_err().to_string();
            assert!(err.contains(needle), "{code}: {err}");
        }
    }
}
