//! `t.timeline.sections`: named stretches of a long timeline, shown as ticks
//! on the timeline bar.

use mlua::{Lua, Table, Value};

use super::{as_number, field, invalid};

/// A named section starting at a time on the timeline.
#[derive(Clone, Debug, PartialEq)]
pub struct Section {
    /// Seconds from the start of the timeline.
    pub time: f64,
    /// What the timeline shows for it.
    pub name: String,
    /// Where the section starts in the video the scene adapts, in seconds;
    /// tools that retime the video's captions onto the scene read it.
    pub source: Option<f64>,
}

/// The sections as the Lua list `pipeline.conf` sees.
pub(super) fn to_table(lua: &Lua, sections: &[Section]) -> mlua::Result<Table> {
    let list = lua.create_table()?;
    for (i, s) in sections.iter().enumerate() {
        let t = lua.create_table()?;
        t.set("time", s.time)?;
        t.set("name", s.name.as_str())?;
        t.set("source", s.source)?;
        list.raw_set(i + 1, t)?;
    }
    Ok(list)
}

/// `t.timeline.sections`, validated and sorted by time; missing means none.
pub(super) fn read(value: Value) -> mlua::Result<Vec<Section>> {
    if value.is_nil() {
        return Ok(Vec::new());
    }
    let list = field(value, "t.timeline.sections", "table")?;
    let mut sections = list
        .sequence_values::<Value>()
        .enumerate()
        .map(|(i, entry)| {
            let name = format!("t.timeline.sections[{}]", i + 1);
            let t = field(entry?, &name, "table")?;
            let time: Value = t.get("time")?;
            let time = as_number(&time)
                .filter(|n| n.is_finite() && *n >= 0.0)
                .ok_or_else(|| invalid(&format!("{name}.time"), "a number at least 0", &time))?;
            let title = match t.get::<Value>("name")? {
                Value::String(s) => s.to_str()?.trim().to_owned(),
                other => return Err(invalid(&format!("{name}.name"), "a string", &other)),
            };
            let source = match t.get::<Value>("source")? {
                Value::Nil => None,
                other => Some(
                    as_number(&other)
                        .filter(|n| n.is_finite() && *n >= 0.0)
                        .ok_or_else(|| {
                            invalid(&format!("{name}.source"), "a number at least 0", &other)
                        })?,
                ),
            };
            Ok(Section {
                time,
                name: title,
                source,
            })
        })
        .collect::<mlua::Result<Vec<_>>>()?;
    sections.sort_by(|a, b| a.time.total_cmp(&b.time));
    Ok(sections)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn reads_sorts_and_round_trips() {
        let lua = Lua::new();
        let value: Value = lua
            .load("return { { time = 30, name = ' Rings ', source = 120 }, { time = 0, name = 'Opening' } }")
            .eval()
            .unwrap();
        let sections = read(value).unwrap();
        assert_eq!(
            sections,
            [
                Section {
                    time: 0.0,
                    name: "Opening".to_owned(),
                    source: None
                },
                Section {
                    time: 30.0,
                    name: "Rings".to_owned(),
                    source: Some(120.0)
                },
            ]
        );
        let back = read(Value::Table(to_table(&lua, &sections).unwrap())).unwrap();
        assert_eq!(back, sections);
        assert!(read(Value::Nil).unwrap().is_empty());
    }

    #[test]
    fn rejects_bad_entries() {
        let lua = Lua::new();
        for (code, message) in [
            (
                "return { { time = -1, name = 'a' } }",
                "t.timeline.sections[1].time must be a number at least 0, got -1",
            ),
            (
                "return { { time = 1 } }",
                "t.timeline.sections[1].name must be a string, got nil",
            ),
            ("return 3", "t.timeline.sections must be a table, got 3"),
        ] {
            let value: Value = lua.load(code).eval().unwrap();
            assert_eq!(
                read(value).unwrap_err().to_string(),
                format!("runtime error: {message}")
            );
        }
    }
}
