//! `t.view`: how the view shows the scene.

use mlua::{Lua, Table, Value};

use super::{as_number, invalid};

/// The camera's projection.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub enum Projection {
    #[default]
    Perspective,
    /// Shows `2 radius tan(fov / 2)` units from top to bottom, what a
    /// perspective camera shows at its focus, so switching keeps the framing.
    Orthographic,
}

/// How triangles are coloured.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub enum Shading {
    /// Lit by the scene lights, depth tested.
    #[default]
    Lit,
    /// Unlit colours drawn in order, later triangles over earlier ones, as a
    /// 2D canvas paints.
    Flat,
}

/// Settings of `t.view`.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct ViewOptions {
    pub projection: Projection,
    /// Whether dragging orbits the camera; pan and zoom stay either way.
    pub orbit: bool,
    /// Whether the ground grid shows.
    pub grid: bool,
    /// `0xRRGGBB` replacing the theme background.
    pub background: Option<u32>,
    pub shading: Shading,
    /// Width:height of a frame the view keeps whole: a canvas narrower than
    /// it shows more above and below rather than cropping its sides.
    pub frame_aspect: Option<f64>,
}

impl Default for ViewOptions {
    fn default() -> ViewOptions {
        ViewOptions {
            projection: Projection::Perspective,
            orbit: true,
            grid: true,
            background: None,
            shading: Shading::Lit,
            frame_aspect: None,
        }
    }
}

impl ViewOptions {
    /// `t.view = '2d'`: a flat front view for diagrams.
    pub const FLAT_2D: ViewOptions = ViewOptions {
        projection: Projection::Orthographic,
        orbit: false,
        grid: false,
        background: None,
        shading: Shading::Flat,
        frame_aspect: None,
    };

    pub(super) fn to_table(self, lua: &Lua) -> mlua::Result<Table> {
        let t = lua.create_table()?;
        t.set(
            "projection",
            match self.projection {
                Projection::Perspective => "perspective",
                Projection::Orthographic => "orthographic",
            },
        )?;
        t.set("orbit", self.orbit)?;
        t.set("grid", self.grid)?;
        t.set("background", self.background)?;
        t.set(
            "shading",
            match self.shading {
                Shading::Lit => "lit",
                Shading::Flat => "flat",
            },
        )?;
        t.set("frameAspect", self.frame_aspect)?;
        Ok(t)
    }

    /// Reads `t.view`: a table of the fields above, or `'2d'` / `'3d'`.
    pub(super) fn from_value(value: Value) -> mlua::Result<ViewOptions> {
        let t = match value {
            Value::String(s) => {
                return match &*s.to_str()? {
                    "2d" => Ok(ViewOptions::FLAT_2D),
                    "3d" => Ok(ViewOptions::default()),
                    _ => Err(invalid(
                        "t.view",
                        "'2d', '3d' or a table",
                        &Value::String(s),
                    )),
                };
            }
            Value::Table(t) => t,
            other => return Err(invalid("t.view", "'2d', '3d' or a table", &other)),
        };
        let mut view = ViewOptions::default();
        let word = |key: &str, words: &[&str]| -> mlua::Result<Option<usize>> {
            let value = t.get::<Value>(key)?;
            if value.is_nil() {
                return Ok(None);
            }
            let found = match &value {
                Value::String(s) => {
                    let s = s.to_str()?;
                    words.iter().position(|w| *w == &*s)
                }
                _ => None,
            };
            let expected = words
                .iter()
                .map(|w| format!("'{w}'"))
                .collect::<Vec<_>>()
                .join(" or ");
            found
                .map(Some)
                .ok_or_else(|| invalid(&format!("t.view.{key}"), &expected, &value))
        };
        if let Some(i) = word("projection", &["perspective", "orthographic"])? {
            view.projection = [Projection::Perspective, Projection::Orthographic][i];
        }
        if let Some(i) = word("shading", &["lit", "flat"])? {
            view.shading = [Shading::Lit, Shading::Flat][i];
        }
        for (key, slot) in [("orbit", &mut view.orbit), ("grid", &mut view.grid)] {
            match t.get::<Value>(key)? {
                Value::Nil => {}
                Value::Boolean(b) => *slot = b,
                other => return Err(invalid(&format!("t.view.{key}"), "a boolean", &other)),
            }
        }
        view.background = match t.get::<Value>("background")? {
            Value::Nil => None,
            value => match as_number(&value) {
                Some(n) if n.fract() == 0.0 && (0.0..=f64::from(0xff_ff_ffu32)).contains(&n) => {
                    Some(n as u32)
                }
                _ => return Err(invalid("t.view.background", "a 0xRRGGBB number", &value)),
            },
        };
        view.frame_aspect = match t.get::<Value>("frameAspect")? {
            Value::Nil => None,
            value => match as_number(&value) {
                Some(n) if n.is_finite() && n > 0.0 => Some(n),
                _ => return Err(invalid("t.view.frameAspect", "a positive number", &value)),
            },
        };
        Ok(view)
    }
}
