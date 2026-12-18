//! `t.params`: scene parameters the page shows as sliders, checkboxes and
//! choices.

use mlua::{Lua, Table, Value};

use super::{as_number, field, invalid};

/// Steps across the range of a number parameter that declares no `step`.
const DEFAULT_STEPS: f64 = 100.0;
/// Snapped numbers are rounded to this, as `web/src/engine/params.ts` does.
const PRECISION: f64 = 1e9;

/// What a parameter holds and the values it accepts.
#[derive(Clone, Debug, PartialEq)]
pub enum ParamKind {
    /// A number from `min` to `max`, snapped to multiples of `step` from `min`.
    Number {
        min: f64,
        max: f64,
        step: f64,
        default: f64,
    },
    /// On or off.
    Boolean { default: bool },
    /// One of a list of strings; `default` indexes `choices`.
    Choice {
        choices: Vec<String>,
        default: usize,
    },
}

/// A scene parameter declared in `t.params`.
#[derive(Clone, Debug, PartialEq)]
pub struct Param {
    /// The key in `pipeline.params`.
    pub name: String,
    /// What the page shows next to the control; the name by default.
    pub label: String,
    pub kind: ParamKind,
}

/// A value of a parameter, as `pipeline.params` gives it to the script.
#[derive(Clone, Debug, PartialEq)]
pub enum ParamValue {
    Number(f64),
    Boolean(bool),
    Choice(String),
}

impl Param {
    /// The value the parameter starts with.
    pub fn default_value(&self) -> ParamValue {
        match &self.kind {
            ParamKind::Number { default, .. } => ParamValue::Number(*default),
            ParamKind::Boolean { default } => ParamValue::Boolean(*default),
            ParamKind::Choice { choices, default } => ParamValue::Choice(choices[*default].clone()),
        }
    }

    /// `value` made valid for this parameter: numbers clamped to the range
    /// and snapped to the step; `None` for a value of another kind or a
    /// choice not on the list.
    pub fn accept(&self, value: &ParamValue) -> Option<ParamValue> {
        match (&self.kind, value) {
            (&ParamKind::Number { min, max, step, .. }, &ParamValue::Number(n))
                if n.is_finite() =>
            {
                let snapped = min + ((n - min) / step).round() * step;
                // Rounded like the page does, so 0.05 steps from 0.6 give 1.45, not 1.4500000000000002.
                let tidy = (snapped.clamp(min, max) * PRECISION).round() / PRECISION;
                Some(ParamValue::Number(tidy))
            }
            (ParamKind::Boolean { .. }, &ParamValue::Boolean(b)) => Some(ParamValue::Boolean(b)),
            (ParamKind::Choice { choices, .. }, ParamValue::Choice(c)) if choices.contains(c) => {
                Some(ParamValue::Choice(c.clone()))
            }
            _ => None,
        }
    }

    /// The parameter as written in `t.params`.
    fn to_table(&self, lua: &Lua) -> mlua::Result<Table> {
        let t = lua.create_table()?;
        t.set(1, self.name.as_str())?;
        t.set("label", self.label.as_str())?;
        match &self.kind {
            ParamKind::Number {
                min,
                max,
                step,
                default,
            } => {
                t.set("min", *min)?;
                t.set("max", *max)?;
                t.set("step", *step)?;
                t.set("default", *default)?;
            }
            ParamKind::Boolean { default } => t.set("default", *default)?,
            ParamKind::Choice { choices, default } => {
                t.set(
                    "choices",
                    lua.create_sequence_from(choices.iter().map(String::as_str))?,
                )?;
                t.set("default", choices[*default].as_str())?;
            }
        }
        Ok(t)
    }

    fn from_table(t: &Table, name: &str) -> mlua::Result<Param> {
        let key = match t.get::<Value>(1)? {
            Value::String(s) if !s.as_bytes().is_empty() => s.to_str()?.to_owned(),
            other => {
                return Err(invalid(
                    &format!("{name}[1]"),
                    "the parameter's name",
                    &other,
                ));
            }
        };
        let name = format!("{name} ('{key}')");
        let label = match t.get::<Value>("label")? {
            Value::Nil => key.clone(),
            Value::String(s) => s.to_str()?.to_owned(),
            other => return Err(invalid(&format!("{name}.label"), "a string", &other)),
        };
        let default: Value = t.get("default")?;
        let choices: Value = t.get("choices")?;
        let kind = if !choices.is_nil() {
            choice(&name, choices, default)?
        } else if let Value::Boolean(default) = default {
            ParamKind::Boolean { default }
        } else {
            number(&name, t, default)?
        };
        Ok(Param {
            name: key,
            label,
            kind,
        })
    }
}

fn choice(name: &str, choices: Value, default: Value) -> mlua::Result<ParamKind> {
    let list = field(choices, &format!("{name}.choices"), "table")?;
    let choices = list
        .sequence_values::<Value>()
        .map(|value| match value? {
            Value::String(s) => Ok(s.to_str()?.to_owned()),
            other => Err(invalid(
                &format!("{name}.choices"),
                "a list of strings",
                &other,
            )),
        })
        .collect::<mlua::Result<Vec<String>>>()?;
    if choices.is_empty() {
        return Err(mlua::Error::runtime(format!(
            "{name}.choices must list at least one string"
        )));
    }
    let default = match &default {
        Value::Nil => 0,
        Value::String(s) => {
            let s = s.to_str()?;
            choices.iter().position(|c| *c == *s).ok_or_else(|| {
                invalid(&format!("{name}.default"), "one of the choices", &default)
            })?
        }
        other => {
            return Err(invalid(
                &format!("{name}.default"),
                "one of the choices",
                other,
            ));
        }
    };
    Ok(ParamKind::Choice { choices, default })
}

fn number(name: &str, t: &Table, default: Value) -> mlua::Result<ParamKind> {
    let finite = |key: &str| -> mlua::Result<Option<f64>> {
        let value: Value = t.get(key)?;
        match (&value, as_number(&value)) {
            (Value::Nil, _) => Ok(None),
            (_, Some(n)) if n.is_finite() => Ok(Some(n)),
            _ => Err(invalid(&format!("{name}.{key}"), "a finite number", &value)),
        }
    };
    let (Some(min), Some(max)) = (finite("min")?, finite("max")?) else {
        return Err(mlua::Error::runtime(format!(
            "{name} needs min and max (a number), choices (a choice) or a boolean default"
        )));
    };
    if max <= min {
        return Err(mlua::Error::runtime(format!(
            "{name}.max must be greater than min, got {max} and {min}"
        )));
    }
    let step = match finite("step")? {
        None => (max - min) / DEFAULT_STEPS,
        Some(step) if step > 0.0 => step,
        Some(_) => {
            return Err(invalid(
                &format!("{name}.step"),
                "a positive number",
                &t.get::<Value>("step")?,
            ));
        }
    };
    let default = match as_number(&default) {
        _ if default.is_nil() => min,
        Some(n) if (min..=max).contains(&n) => n,
        _ => {
            return Err(invalid(
                &format!("{name}.default"),
                &format!("a number from {min} to {max}"),
                &default,
            ));
        }
    };
    Ok(ParamKind::Number {
        min,
        max,
        step,
        default,
    })
}

/// `t.params`, validated, in the order the script lists them.
pub(super) fn read(value: Value) -> mlua::Result<Vec<Param>> {
    let list = field(value, "t.params", "table")?;
    let mut params: Vec<Param> = Vec::new();
    for (i, entry) in list.sequence_values::<Value>().enumerate() {
        let name = format!("t.params[{}]", i + 1);
        let param = Param::from_table(&field(entry?, &name, "table")?, &name)?;
        if params.iter().any(|p| p.name == param.name) {
            return Err(mlua::Error::runtime(format!(
                "{name} repeats the parameter name '{}'",
                param.name
            )));
        }
        params.push(param);
    }
    Ok(params)
}

/// `params` in the shape `t.params` takes.
pub(super) fn to_table(lua: &Lua, params: &[Param]) -> mlua::Result<Table> {
    let tables = params
        .iter()
        .map(|p| p.to_table(lua))
        .collect::<mlua::Result<Vec<_>>>()?;
    lua.create_sequence_from(tables)
}

impl mlua::IntoLua for &ParamValue {
    fn into_lua(self, lua: &Lua) -> mlua::Result<Value> {
        Ok(match self {
            ParamValue::Number(n) => Value::Number(*n),
            ParamValue::Boolean(b) => Value::Boolean(*b),
            ParamValue::Choice(c) => Value::String(lua.create_string(c)?),
        })
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn params(lua: &Lua, code: &str) -> mlua::Result<Vec<Param>> {
        read(lua.load(code).eval::<Value>()?)
    }

    #[test]
    fn reads_the_three_kinds_in_order() {
        let lua = Lua::new();
        let list = params(
            &lua,
            "return {
               { 'r', label = 'Radius', min = 0, max = 3, step = 0.5, default = 1 },
               { 'normals', default = true },
               { 'mode', choices = { 'wire', 'solid' }, default = 'solid' },
               { 'k', min = -1, max = 1 },
             }",
        )
        .unwrap();
        let names: Vec<_> = list.iter().map(|p| p.name.as_str()).collect();
        assert_eq!(names, ["r", "normals", "mode", "k"]);
        assert_eq!(list[0].label, "Radius");
        assert_eq!(list[1].label, "normals");
        assert_eq!(
            list[0].kind,
            ParamKind::Number {
                min: 0.0,
                max: 3.0,
                step: 0.5,
                default: 1.0
            }
        );
        assert_eq!(list[1].default_value(), ParamValue::Boolean(true));
        assert_eq!(list[2].default_value(), ParamValue::Choice("solid".into()));
        assert_eq!(
            list[3].kind,
            ParamKind::Number {
                min: -1.0,
                max: 1.0,
                step: 0.02,
                default: -1.0
            }
        );
    }

    #[test]
    fn accepts_values_of_its_kind_only() {
        let lua = Lua::new();
        let list = params(
            &lua,
            "return { { 'r', min = 0, max = 3, step = 0.5 }, { 'b', default = false },
                      { 'c', choices = { 'x', 'y' } } }",
        )
        .unwrap();
        let n = |v| list[0].accept(&ParamValue::Number(v));
        assert_eq!(n(1.2), Some(ParamValue::Number(1.0)));
        assert_eq!(n(9.0), Some(ParamValue::Number(3.0)));
        assert_eq!(n(-2.0), Some(ParamValue::Number(0.0)));
        assert_eq!(n(f64::NAN), None);
        let fine = Param {
            name: "f".into(),
            label: "f".into(),
            kind: ParamKind::Number {
                min: 0.6,
                max: 2.0,
                step: 0.05,
                default: 1.2,
            },
        };
        assert_eq!(
            fine.accept(&ParamValue::Number(1.45)),
            Some(ParamValue::Number(1.45))
        );
        assert_eq!(list[0].accept(&ParamValue::Boolean(true)), None);
        assert_eq!(
            list[1].accept(&ParamValue::Boolean(true)),
            Some(ParamValue::Boolean(true))
        );
        assert_eq!(list[2].accept(&ParamValue::Choice("z".into())), None);
        assert_eq!(
            list[2].accept(&ParamValue::Choice("y".into())),
            Some(ParamValue::Choice("y".into()))
        );
    }

    #[test]
    fn rejects_bad_declarations() {
        let lua = Lua::new();
        for (code, needle) in [
            ("return 3", "t.params must be a table, got 3"),
            ("return { 'a' }", "t.params[1] must be a table, got string"),
            (
                "return { { min = 0, max = 1 } }",
                "t.params[1][1] must be the parameter's name, got nil",
            ),
            ("return { { 'a' } }", "t.params[1] ('a') needs min and max"),
            (
                "return { { 'a', min = 1, max = 1 } }",
                "t.params[1] ('a').max must be greater than min",
            ),
            (
                "return { { 'a', min = 0, max = 1, step = 0 } }",
                "t.params[1] ('a').step must be a positive number, got 0",
            ),
            (
                "return { { 'a', min = 0, max = 1, default = 2 } }",
                "t.params[1] ('a').default must be a number from 0 to 1, got 2",
            ),
            (
                "return { { 'a', min = 0, max = 'x' } }",
                "t.params[1] ('a').max must be a finite number, got string",
            ),
            (
                "return { { 'a', choices = {} } }",
                "t.params[1] ('a').choices must list at least one string",
            ),
            (
                "return { { 'a', choices = { 1 } } }",
                "t.params[1] ('a').choices must be a list of strings, got 1",
            ),
            (
                "return { { 'a', choices = { 'x' }, default = 'y' } }",
                "t.params[1] ('a').default must be one of the choices",
            ),
            (
                "return { { 'a', default = true }, { 'a', default = false } }",
                "t.params[2] repeats the parameter name 'a'",
            ),
        ] {
            let err = params(&lua, code).unwrap_err().to_string();
            assert!(err.contains(needle), "{code}: {err}");
        }
    }
}
