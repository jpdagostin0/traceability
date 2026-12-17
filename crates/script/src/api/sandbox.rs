//! Restricts the standard library and captures `print`.
//!
//! Only the base, `string`, `table` and `math` libraries are opened. Real
//! files cannot be read (`require` only sees project files), and
//! `load`/`loadstring` accept source text only: Lua 5.1 does not verify
//! precompiled bytecode, which could corrupt the VM.

use std::rc::Rc;

use mlua::chunk::ChunkMode;
use mlua::{Function, Lua, LuaString, MultiValue, Value};

use super::Shared;
use crate::error::ScriptError;

pub(super) fn install(lua: &Lua, shared: &Rc<Shared>) -> mlua::Result<()> {
    let globals = lua.globals();
    for name in [
        "dofile", "loadfile", "require", "module", "package", "io", "os", "debug",
    ] {
        globals.raw_set(name, Value::Nil)?;
    }
    let logs = Rc::clone(&shared.logs);
    let print = lua.create_function(move |_, args: MultiValue| {
        let mut line = String::new();
        for (i, value) in args.iter().enumerate() {
            if i > 0 {
                line.push('\t');
            }
            match value {
                Value::String(s) => line.push_str(&s.to_string_lossy()),
                other => line.push_str(&other.to_string()?),
            }
        }
        if let Ok(mut logs) = logs.try_borrow_mut() {
            logs.push(line);
        }
        Ok(())
    })?;
    globals.raw_set("print", print)?;
    globals.raw_set("loadstring", lua.create_function(loadstring)?)?;
    globals.raw_set("load", lua.create_function(load)?)?;
    Ok(())
}

fn compile(lua: &Lua, source: &[u8], name: Option<String>) -> mlua::Result<(Value, Value)> {
    let name = name.map_or_else(|| "=(load)".to_owned(), |n| format!("={n}"));
    match lua
        .load(source)
        .set_name(name)
        .set_mode(ChunkMode::Text)
        .into_function()
    {
        Ok(f) => Ok((Value::Function(f), Value::Nil)),
        Err(e) => Ok((
            Value::Nil,
            Value::String(lua.create_string(ScriptError::from(e).message)?),
        )),
    }
}

fn loadstring(
    lua: &Lua,
    (source, name): (LuaString, Option<String>),
) -> mlua::Result<(Value, Value)> {
    compile(lua, &source.as_bytes(), name)
}

fn load(lua: &Lua, (source, name): (Value, Option<String>)) -> mlua::Result<(Value, Value)> {
    match source {
        Value::String(s) => compile(lua, &s.as_bytes(), name),
        Value::Function(reader) => compile(lua, &read_all(&reader)?, name),
        other => Err(mlua::Error::runtime(format!(
            "bad argument #1 to 'load' (function expected, got {})",
            other.type_name()
        ))),
    }
}

fn read_all(reader: &Function) -> mlua::Result<Vec<u8>> {
    let mut source = Vec::new();
    loop {
        match reader.call::<Value>(())? {
            Value::String(piece) if !piece.as_bytes().is_empty() => {
                source.extend_from_slice(&piece.as_bytes())
            }
            Value::Nil | Value::String(_) => return Ok(source),
            _ => return Err(mlua::Error::runtime("reader function must return a string")),
        }
    }
}
