//! Script errors as the editor shows them: a message and a line.

use std::fmt;

/// Name of the script chunk; Lua prefixes positions in messages with it.
pub(crate) const CHUNK: &str = "script";

/// An error raised while loading or running a script.
#[derive(Clone, Debug, PartialEq, Eq)]
pub struct ScriptError {
    /// Lua-style message, `script:12: attempt to call a nil value` when the
    /// line is known.
    pub message: String,
    /// 1-based line in the script.
    pub line: Option<u32>,
}

impl ScriptError {
    /// An error that is not tied to a line of the script.
    pub fn new(message: impl Into<String>) -> ScriptError {
        ScriptError {
            message: message.into(),
            line: None,
        }
    }
}

impl fmt::Display for ScriptError {
    fn fmt(&self, f: &mut fmt::Formatter<'_>) -> fmt::Result {
        f.write_str(&self.message)
    }
}

impl std::error::Error for ScriptError {}

impl From<mlua::Error> for ScriptError {
    fn from(error: mlua::Error) -> ScriptError {
        let mut traceback_line = None;
        let message = describe(&error, &mut traceback_line);
        match script_line(&message) {
            Some(line) => ScriptError {
                message,
                line: Some(line),
            },
            None => match traceback_line {
                Some(line) => ScriptError {
                    message: format!("{CHUNK}:{line}: {message}"),
                    line: Some(line),
                },
                None => ScriptError {
                    message,
                    line: None,
                },
            },
        }
    }
}

/// Renders the root cause of `error` without tracebacks, recording in
/// `line` the innermost script line found in a traceback on the way.
fn describe(error: &mlua::Error, line: &mut Option<u32>) -> String {
    use mlua::Error as E;
    match error {
        E::CallbackError { traceback, cause } => {
            if let Some(l) = script_line(traceback) {
                *line = Some(l);
            }
            describe(cause, line)
        }
        E::RuntimeError(message) => {
            let (message, traceback) = split_traceback(message);
            if let Some(l) = traceback.and_then(script_line) {
                *line = Some(l);
            }
            message.to_owned()
        }
        E::SyntaxError { message, .. } => split_traceback(message).0.to_owned(),
        E::MemoryError(_) => "not enough memory".to_owned(),
        E::BadArgument {
            to,
            pos,
            name,
            cause,
        } => {
            // Methods count `self` as argument 1; scripts do not see it.
            let method = to.as_deref().is_some_and(|to| lua_name(to).contains(':'));
            let pos = if method { pos.saturating_sub(1) } else { *pos };
            let mut text = match name {
                Some(name) => format!("bad argument '{name}'"),
                None => format!("bad argument #{pos}"),
            };
            if let Some(to) = to {
                text.push_str(&format!(" to '{}'", lua_name(to)));
            }
            format!("{text} ({})", describe(cause, line))
        }
        E::FromLuaConversionError { from, to, message } => {
            let mut text = format!("{} expected, got {from}", lua_type(to));
            // mlua's detail repeats the expectation for plain type mismatches.
            if let Some(message) = message.as_deref().filter(|m| !m.starts_with("expected ")) {
                text.push_str(&format!(" ({message})"));
            }
            text
        }
        E::WithContext { context, cause } => format!("{context}: {}", describe(cause, line)),
        E::UserDataBorrowError | E::UserDataBorrowMutError => {
            "the object is already in use by the function that called back into the script"
                .to_owned()
        }
        E::ExternalError(error) => error.to_string(),
        other => other.to_string(),
    }
}

/// Splits Lua's `stack traceback:` suffix off a message.
fn split_traceback(message: &str) -> (&str, Option<&str>) {
    match message.find("\nstack traceback:") {
        Some(at) => (&message[..at], Some(&message[at..])),
        None => (message, None),
    }
}

/// The first `script:<line>:` position in `text`.
fn script_line(text: &str) -> Option<u32> {
    let prefix = format!("{CHUNK}:");
    let mut rest = text;
    while let Some(at) = rest.find(&prefix) {
        let after = &rest[at + prefix.len()..];
        let digits = after.bytes().take_while(u8::is_ascii_digit).count();
        if digits > 0 && after.as_bytes().get(digits) == Some(&b':') {
            return after[..digits].parse().ok();
        }
        rest = after;
    }
    None
}

/// `Pass.torus` as scripts write it: `pl:torus`.
fn lua_name(name: &str) -> String {
    match name.split_once('.') {
        Some(("Pass", method)) => format!("pl:{method}"),
        Some(("Track", method)) => format!("track:{method}"),
        _ => name.to_owned(),
    }
}

/// Lua's name for the type a Rust conversion wanted.
fn lua_type(rust: &str) -> &str {
    match rust {
        "f32" | "f64" | "i8" | "i16" | "i32" | "i64" | "u8" | "u16" | "u32" | "u64" | "usize"
        | "isize" | "Number" | "Integer" => "number",
        "String" | "LuaString" | "BString" => "string",
        "Function" => "function",
        "Table" => "table",
        "bool" => "boolean",
        other => other,
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn finds_script_lines() {
        assert_eq!(script_line("script:12: boom"), Some(12));
        assert_eq!(
            script_line("in function <script:3>\n\tscript:7: in main"),
            Some(7)
        );
        assert_eq!(script_line("[C]: in ?"), None);
    }

    #[test]
    fn names_methods_like_scripts_do() {
        assert_eq!(lua_name("Pass.torus"), "pl:torus");
        assert_eq!(lua_name("pipeline.math.lerp"), "pipeline.math.lerp");
    }
}
