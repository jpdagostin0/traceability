//! Splits a doc comment into its Doxygen tags and the remaining text.

use std::sync::LazyLock;

use regex::Regex;

use crate::diag::Diagnostics;
use crate::parse::DocLine;

/// A tag value with the line it was written on.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct Tagged {
    pub line: u32,
    pub value: String,
}

/// `@param name `type` text`.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ParamDoc {
    pub line: u32,
    pub name: String,
    /// The type without the optional marker; `None` when not given.
    pub ty: Option<String>,
    pub optional: bool,
    /// Doxygen text, possibly several lines.
    pub description: String,
}

/// `@return `type` text`.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct ReturnDoc {
    pub line: u32,
    pub ty: Option<String>,
    pub description: String,
}

/// A doc comment with its tags pulled out.
#[derive(Debug, Clone, Default, PartialEq, Eq)]
pub struct Doc {
    /// Text of `@brief`, if present.
    pub brief: Option<String>,
    /// Everything that is not a structural tag. Code blocks are already
    /// Markdown fences (`@code{.lua}` becomes "```lua").
    pub body: Vec<String>,
    pub params: Vec<ParamDoc>,
    pub returns: Vec<ReturnDoc>,
    /// `@lua` signatures, in order; more than one means overloads.
    pub lua: Vec<Tagged>,
    /// `@luafield name `type` text`, parsed like a parameter.
    pub lua_field: Option<ParamDoc>,
    /// `@type `type`` for fields declared with `@lua name`.
    pub field_type: Option<Tagged>,
    pub lua_class: Option<Tagged>,
    pub lua_module: Option<Tagged>,
    /// `@luaoperator add(Matrix): Matrix`, for the class of `lua_module`.
    pub lua_operators: Vec<Tagged>,
    pub callback: bool,
}

impl Doc {
    /// Whether the comment documents part of the Lua API.
    pub fn is_lua(&self) -> bool {
        !self.lua.is_empty() || self.lua_field.is_some()
    }
}

static TAG: LazyLock<Regex> = LazyLock::new(|| {
    Regex::new(r"^[@\\]([A-Za-z]+)(\{[^}]*\})?(\[[^\]]*\])?(?:\s+(.*))?$").unwrap()
});

#[derive(Clone, Copy)]
enum Continue {
    Body,
    Brief,
    Param(usize),
    Return(usize),
    Field,
}

/// Splits `lines` into tags and body text. `file` is used for diagnostics.
pub fn split(file: &str, lines: &[DocLine], diags: &mut Diagnostics) -> Doc {
    let mut doc = Doc::default();
    let mut target = Continue::Body;
    // Line of the `@code` that opened the current block, and the closing
    // marker Markdown expects.
    let mut code: Option<(u32, &'static str)> = None;

    for DocLine { line, text } in lines {
        let line = *line;
        let trimmed = text.trim();

        if let Some((_, end)) = code {
            if end == "@endcode" {
                if let Some(pos) = find_endcode(text) {
                    let before = &text[..pos];
                    if !before.trim().is_empty() {
                        doc.body.push(before.trim_end().to_owned());
                    }
                    doc.body.push("```".to_owned());
                    code = None;
                } else {
                    doc.body.push(text.clone());
                }
            } else {
                doc.body.push(text.clone());
                if trimmed.starts_with(end) {
                    code = None;
                }
            }
            continue;
        }

        if trimmed.starts_with("```") || trimmed.starts_with("~~~") {
            let fence = if trimmed.starts_with("```") {
                "```"
            } else {
                "~~~"
            };
            code = Some((line, fence));
            target = Continue::Body;
            doc.body.push(text.clone());
            continue;
        }

        if let Some(caps) = TAG.captures(trimmed) {
            let tag = caps[1].to_owned();
            let braces = caps.get(2).map_or("", |m| m.as_str());
            let rest = caps.get(4).map_or("", |m| m.as_str()).trim();
            match tag.as_str() {
                "brief" | "short" => {
                    append(&mut doc.brief, rest);
                    target = Continue::Brief;
                }
                "lua" => {
                    if rest.is_empty() {
                        diags.error(
                            file,
                            line,
                            "@lua needs a signature, e.g. `@lua pass:push()`",
                        );
                    } else {
                        doc.lua.push(Tagged {
                            line,
                            value: rest.to_owned(),
                        });
                    }
                    target = Continue::Body;
                }
                "callback" | "luacallback" => {
                    doc.callback = true;
                    if !rest.is_empty() {
                        doc.lua.push(Tagged {
                            line,
                            value: rest.to_owned(),
                        });
                    }
                    target = Continue::Body;
                }
                "luaclass" | "luamodule" => {
                    let name = rest.split_whitespace().next().unwrap_or("");
                    if name.is_empty() {
                        diags.error(file, line, format!("@{tag} needs a name"));
                    } else {
                        let tagged = Some(Tagged {
                            line,
                            value: name.to_owned(),
                        });
                        if tag == "luaclass" {
                            doc.lua_class = tagged;
                        } else {
                            doc.lua_module = tagged;
                        }
                    }
                    target = Continue::Body;
                }
                "luaoperator" => {
                    if rest.is_empty() {
                        diags.error(
                            file,
                            line,
                            "@luaoperator needs an operator, e.g. `@luaoperator add(Vec): Vec`",
                        );
                    } else {
                        doc.lua_operators.push(Tagged {
                            line,
                            value: rest.to_owned(),
                        });
                    }
                    target = Continue::Body;
                }
                "luafield" => {
                    if let Some(field) = parse_param(file, line, rest, diags) {
                        doc.lua_field = Some(field);
                        target = Continue::Field;
                    }
                }
                "type" | "luatype" => {
                    let (ty, _) = take_type(rest).unwrap_or((None, rest));
                    let ty = ty.or_else(|| rest.split_whitespace().next().map(str::to_owned));
                    match ty {
                        Some(value) => doc.field_type = Some(Tagged { line, value }),
                        None => diags.error(file, line, "@type needs a type, e.g. @type `number`"),
                    }
                    target = Continue::Body;
                }
                "param" | "arg" => {
                    let rest = match caps.get(3) {
                        Some(_) => rest,
                        None => strip_direction(rest),
                    };
                    target = match parse_param(file, line, rest, diags) {
                        Some(param) => {
                            doc.params.push(param);
                            Continue::Param(doc.params.len() - 1)
                        }
                        None => Continue::Body,
                    };
                }
                "return" | "returns" | "result" => match take_type(rest) {
                    Ok((ty, description)) => {
                        doc.returns.push(ReturnDoc {
                            line,
                            ty,
                            description: description.to_owned(),
                        });
                        target = Continue::Return(doc.returns.len() - 1);
                    }
                    Err(message) => {
                        diags.error(file, line, message);
                        target = Continue::Body;
                    }
                },
                "code" | "verbatim" => {
                    let lang = braces.trim_matches(|c| c == '{' || c == '}' || c == '.');
                    let lang = if tag == "verbatim" { "text" } else { lang };
                    doc.body.push(format!("```{lang}"));
                    code = Some((line, "@endcode"));
                    target = Continue::Body;
                    let after = caps.get(4).map_or("", |m| m.as_str());
                    if let Some(pos) = find_endcode(after) {
                        doc.body.push(after[..pos].trim().to_owned());
                        doc.body.push("```".to_owned());
                        code = None;
                    } else if !after.trim().is_empty() {
                        doc.body.push(after.trim().to_owned());
                    }
                }
                "endcode" | "endverbatim" => {
                    diags.error(file, line, format!("@{tag} without a matching @code"));
                }
                _ => {
                    if tag.starts_with("lua") {
                        diags.warn(file, line, format!("unknown tag @{tag}"));
                    }
                    doc.body.push(text.clone());
                    target = Continue::Body;
                }
            }
            continue;
        }

        if trimmed.is_empty() {
            target = Continue::Body;
            doc.body.push(String::new());
            continue;
        }

        match target {
            Continue::Body => doc.body.push(text.clone()),
            Continue::Brief => append(&mut doc.brief, trimmed),
            Continue::Param(i) => push_line(&mut doc.params[i].description, trimmed),
            Continue::Return(i) => push_line(&mut doc.returns[i].description, trimmed),
            Continue::Field => {
                if let Some(field) = &mut doc.lua_field {
                    push_line(&mut field.description, trimmed);
                }
            }
        }
    }

    if let Some((line, end)) = code {
        if end == "@endcode" {
            diags.error(file, line, "@code without a matching @endcode");
            doc.body.push("```".to_owned());
        } else {
            diags.error(file, line, "unterminated code fence");
            doc.body.push(end.to_owned());
        }
    }
    doc
}

fn find_endcode(text: &str) -> Option<usize> {
    ["@endcode", "\\endcode", "@endverbatim", "\\endverbatim"]
        .iter()
        .filter_map(|marker| text.find(marker))
        .min()
}

fn append(slot: &mut Option<String>, text: &str) {
    match slot {
        Some(existing) => push_line(existing, text),
        None => *slot = Some(text.to_owned()),
    }
}

fn push_line(existing: &mut String, text: &str) {
    if text.is_empty() {
        return;
    }
    if !existing.is_empty() {
        existing.push('\n');
    }
    existing.push_str(text);
}

/// `@param [in] x` written with a space before the direction.
fn strip_direction(rest: &str) -> &str {
    if let Some(end) = rest.strip_prefix('[').and_then(|r| r.find(']')) {
        let inner = &rest[1..end + 1];
        let direction = inner
            .split(|c: char| c == ',' || c.is_whitespace())
            .filter(|w| !w.is_empty())
            .all(|w| matches!(w, "in" | "out" | "optional"));
        if direction {
            return rest[end + 2..].trim_start();
        }
    }
    rest
}

/// Reads a type in backticks (`` `number` ``) or braces (`{number}`) at
/// the start of `text`. Returns the type, if any, and the remaining text.
fn take_type(text: &str) -> Result<(Option<String>, &str), String> {
    let text = text.trim_start();
    if let Some(after) = text.strip_prefix("``") {
        let end = after.find("``").ok_or("unclosed `` in type")?;
        return Ok((
            Some(after[..end].trim().to_owned()),
            after[end + 2..].trim(),
        ));
    }
    if let Some(after) = text.strip_prefix('`') {
        let end = after.find('`').ok_or("unclosed ` in type")?;
        return Ok((
            Some(after[..end].trim().to_owned()),
            after[end + 1..].trim(),
        ));
    }
    if text.starts_with('{') {
        let mut depth = 0;
        for (i, c) in text.char_indices() {
            match c {
                '{' => depth += 1,
                '}' => {
                    depth -= 1;
                    if depth == 0 {
                        return Ok((Some(text[1..i].trim().to_owned()), text[i + 1..].trim()));
                    }
                }
                _ => {}
            }
        }
        return Err("unclosed { in type".to_owned());
    }
    Ok((None, text))
}

/// Splits a `?` or `|nil` optional marker off a type.
pub fn split_optional(ty: &str) -> (String, bool) {
    let ty = ty.trim();
    if let Some(base) = ty.strip_suffix('?') {
        return (base.trim().to_owned(), true);
    }
    for marker in ["|nil", "| nil"] {
        if let Some(base) = ty.strip_suffix(marker) {
            return (base.trim().to_owned(), true);
        }
    }
    for marker in ["nil|", "nil |"] {
        if let Some(base) = ty.strip_prefix(marker) {
            return (base.trim().to_owned(), true);
        }
    }
    (ty.to_owned(), false)
}

/// `name `type` text`, `name? `type` text`, `[name] text` or
/// `` `type` name text``.
fn parse_param(file: &str, line: u32, rest: &str, diags: &mut Diagnostics) -> Option<ParamDoc> {
    let (mut ty, mut name, description) = if rest.starts_with('`') || rest.starts_with('{') {
        match take_type(rest) {
            Ok((ty, after)) => {
                let (name, description) = split_word(after);
                (ty, name, description)
            }
            Err(message) => {
                diags.error(file, line, message);
                return None;
            }
        }
    } else {
        let (name, after) = split_word(rest);
        match take_type(after) {
            Ok((ty, description)) => (ty, name, description),
            Err(message) => {
                diags.error(file, line, message);
                return None;
            }
        }
    };
    if name.is_empty() {
        diags.error(file, line, "parameter without a name");
        return None;
    }
    let mut optional = false;
    if let Some(inner) = name.strip_prefix('[').and_then(|n| n.strip_suffix(']')) {
        name = inner;
        optional = true;
    }
    if let Some(base) = name.strip_suffix('?') {
        name = base;
        optional = true;
    }
    if let Some(t) = ty.take() {
        let (base, opt) = split_optional(&t);
        optional |= opt;
        ty = Some(base);
    }
    let description = description.trim_start_matches(['-', ':']).trim();
    Some(ParamDoc {
        line,
        name: name.to_owned(),
        ty: ty.filter(|t| !t.is_empty()),
        optional,
        description: description.to_owned(),
    })
}

fn split_word(text: &str) -> (&str, &str) {
    let text = text.trim_start();
    match text.find(char::is_whitespace) {
        Some(end) => (&text[..end], text[end..].trim_start()),
        None => (text, ""),
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn lines(text: &str) -> Vec<DocLine> {
        text.lines()
            .enumerate()
            .map(|(i, t)| DocLine {
                line: i as u32 + 1,
                text: t.to_owned(),
            })
            .collect()
    }

    fn split_ok(text: &str) -> Doc {
        let mut diags = Diagnostics::default();
        let doc = split("f.rs", &lines(text), &mut diags);
        let all: Vec<_> = diags.iter().map(|d| d.to_string()).collect();
        assert!(all.is_empty(), "{all:?}");
        doc
    }

    fn errors(text: &str) -> Vec<String> {
        let mut diags = Diagnostics::default();
        split("f.rs", &lines(text), &mut diags);
        diags
            .into_sorted()
            .into_iter()
            .map(|d| d.to_string())
            .collect()
    }

    #[test]
    fn the_reference_example() {
        let doc = split_ok(
            "@brief Tessellates a parametric surface.\n\nThe function is called once per grid vertex.\n\n\
             @lua pass:surface(fn, opts)\n\
             @param fn `fun(u: number, v: number): number, number, number` Maps parameters to a point.\n\
             @param opts `table?` Ranges and tessellation.\n\
             @code{.lua}\npass:surface(function(u, v) return u, v, 0 end)\n@endcode",
        );
        assert_eq!(
            doc.brief.as_deref(),
            Some("Tessellates a parametric surface.")
        );
        assert_eq!(doc.lua[0].value, "pass:surface(fn, opts)");
        assert_eq!(
            doc.params[0].ty.as_deref(),
            Some("fun(u: number, v: number): number, number, number")
        );
        assert!(!doc.params[0].optional);
        assert_eq!(doc.params[1].ty.as_deref(), Some("table"));
        assert!(doc.params[1].optional);
        assert_eq!(
            doc.body,
            [
                "",
                "The function is called once per grid vertex.",
                "",
                "```lua",
                "pass:surface(function(u, v) return u, v, 0 end)",
                "```"
            ]
        );
    }

    #[test]
    fn liberal_forms() {
        let doc = split_ok(
            "\\brief Starts\nhere.\n\\returns {number} The value,\n  over two lines.\n\
             @param[in] x? A coordinate\n  continued.\n@param `string` name The name.\n@param [y] - no type",
        );
        assert_eq!(doc.brief.as_deref(), Some("Starts\nhere."));
        assert_eq!(doc.returns[0].ty.as_deref(), Some("number"));
        assert_eq!(doc.returns[0].description, "The value,\nover two lines.");
        assert_eq!(doc.params[0].name, "x");
        assert!(doc.params[0].optional);
        assert_eq!(doc.params[0].ty, None);
        assert_eq!(doc.params[0].description, "A coordinate\ncontinued.");
        assert_eq!(
            (doc.params[1].name.as_str(), doc.params[1].ty.as_deref()),
            ("name", Some("string"))
        );
        assert_eq!(
            (doc.params[2].name.as_str(), doc.params[2].optional),
            ("y", true)
        );
        assert_eq!(doc.params[2].description, "no type");
    }

    #[test]
    fn several_code_blocks_and_fences() {
        let doc = split_ok(
            "@code\na()\n@endcode\ntext\n```\n@param inside\n```\n@code{.lua} b() @endcode",
        );
        assert_eq!(
            doc.body,
            [
                "```",
                "a()",
                "```",
                "text",
                "```",
                "@param inside",
                "```",
                "```lua",
                "b()",
                "```"
            ]
        );
        assert!(doc.params.is_empty());
    }

    #[test]
    fn lua_tags() {
        let doc = split_ok(
            "@callback\n@lua function pipeline.draw(pass)\n@luaclass Pass\n@luamodule Pass\n@luafield t.title `string` Window title.\n@type `number`",
        );
        assert!(doc.callback);
        assert_eq!(doc.lua[0].line, 2);
        assert_eq!(doc.lua_class.unwrap().value, "Pass");
        assert_eq!(doc.lua_module.unwrap().value, "Pass");
        let field = doc.lua_field.unwrap();
        assert_eq!(
            (field.name.as_str(), field.ty.as_deref()),
            ("t.title", Some("string"))
        );
        assert_eq!(doc.field_type.unwrap().value, "number");
        let doc = split_ok("@luamodule Vec\n@luaoperator add(Vec): Vec\n@luaoperator unm: Vec");
        let operators: Vec<&str> = doc.lua_operators.iter().map(|t| t.value.as_str()).collect();
        assert_eq!(operators, ["add(Vec): Vec", "unm: Vec"]);
        assert!(doc.body.is_empty());
    }

    #[test]
    fn malformed_tags_report_their_line() {
        assert_eq!(
            errors("ok\n@lua"),
            ["f.rs:2: error: @lua needs a signature, e.g. `@lua pass:push()`"]
        );
        assert_eq!(
            errors("@param x `number"),
            ["f.rs:1: error: unclosed ` in type"]
        );
        assert_eq!(
            errors("a\n@code{.lua}\nx"),
            ["f.rs:2: error: @code without a matching @endcode"]
        );
        assert_eq!(
            errors("@endcode"),
            ["f.rs:1: error: @endcode without a matching @code"]
        );
        assert_eq!(
            errors("@param"),
            ["f.rs:1: error: parameter without a name"]
        );
        assert_eq!(
            errors("@luathing x"),
            ["f.rs:1: warning: unknown tag @luathing"]
        );
    }

    #[test]
    fn optional_markers() {
        assert_eq!(split_optional("number?"), ("number".into(), true));
        assert_eq!(split_optional("number|nil"), ("number".into(), true));
        assert_eq!(
            split_optional("fun(): number?"),
            ("fun(): number".into(), true)
        );
        assert_eq!(split_optional("table"), ("table".into(), false));
    }
}
