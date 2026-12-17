//! Parses the signature of an `@lua` tag.

use std::sync::LazyLock;

use regex::Regex;

/// A parameter named in a Lua signature.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct SigParam {
    pub name: String,
    /// Written `x?`, `[x]` or `x = default`.
    pub optional: bool,
}

/// `pass:surface(fn, opts)`, `function pipeline.draw(pass)` or `t.title`.
#[derive(Debug, Clone, PartialEq, Eq)]
pub struct LuaSig {
    /// The signature without a leading `function` keyword.
    pub written: String,
    /// `pass:surface`.
    pub name: String,
    /// Name segments: `["pass", "surface"]`.
    pub path: Vec<String>,
    /// The last separator is `:`.
    pub method: bool,
    /// `None` for a field (no parentheses).
    pub params: Option<Vec<SigParam>>,
    /// Written as `function name(...)`, the way a callback is defined.
    pub function_keyword: bool,
}

static NAME: LazyLock<Regex> =
    LazyLock::new(|| Regex::new(r"^[A-Za-z_]\w*(?:\.[A-Za-z_]\w*)*(?::[A-Za-z_]\w*)?$").unwrap());
static IDENT: LazyLock<Regex> = LazyLock::new(|| Regex::new(r"^(?:[A-Za-z_]\w*|\.\.\.)$").unwrap());

/// Parses a signature, returning a message suitable for a diagnostic.
pub fn parse(text: &str) -> Result<LuaSig, String> {
    let mut text = text.trim();
    let function_keyword = text.starts_with("function ");
    if function_keyword {
        text = text["function ".len()..].trim_start();
    }
    if let Some(head) = text.strip_suffix(" end") {
        text = head.trim_end();
    }
    let name_end = text
        .find(|c: char| c == '(' || c.is_whitespace())
        .unwrap_or(text.len());
    let name = &text[..name_end];
    if !NAME.is_match(name) {
        return Err(format!(
            "`{name}` is not a Lua name like `pipeline.timeline.get`, `pass:sphere` or `t.title`"
        ));
    }
    let rest = text[name_end..].trim_start();
    let (params, written) = if let Some(list) = rest.strip_prefix('(') {
        let close = list
            .find(')')
            .ok_or_else(|| format!("missing `)` in `{text}`"))?;
        let params = parse_params(&list[..close])?;
        let written = format!("{name}({})", list[..close].trim());
        (Some(params), written)
    } else if rest.is_empty() {
        if function_keyword {
            return Err(format!("`function {name}` needs a parameter list"));
        }
        (None, name.to_owned())
    } else {
        return Err(format!("unexpected `{rest}` after `{name}`"));
    };
    let method = name.contains(':');
    let path = name.split(['.', ':']).map(str::to_owned).collect();
    Ok(LuaSig {
        written,
        name: name.to_owned(),
        path,
        method,
        params,
        function_keyword,
    })
}

fn parse_params(list: &str) -> Result<Vec<SigParam>, String> {
    let mut params = Vec::new();
    for raw in list.split(',') {
        let mut name = raw.trim();
        if name.is_empty() {
            if list.trim().is_empty() {
                break;
            }
            return Err(format!("empty parameter in `({list})`"));
        }
        let mut optional = false;
        if let Some((head, _default)) = name.split_once('=') {
            name = head.trim();
            optional = true;
        }
        if let Some(inner) = name.strip_prefix('[').and_then(|n| n.strip_suffix(']')) {
            name = inner.trim();
            optional = true;
        }
        if let Some(base) = name.strip_suffix('?') {
            name = base;
            optional = true;
        }
        if !IDENT.is_match(name) {
            return Err(format!("`{}` is not a parameter name", raw.trim()));
        }
        params.push(SigParam {
            name: name.to_owned(),
            optional,
        });
    }
    Ok(params)
}

impl LuaSig {
    /// The first name segment: `pipeline`, `pass`, `t`.
    pub fn root(&self) -> &str {
        &self.path[0]
    }

    /// The last name segment: `surface`.
    pub fn member(&self) -> &str {
        self.path.last().map(String::as_str).unwrap_or_default()
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn names(sig: &LuaSig) -> Vec<(&str, bool)> {
        sig.params
            .as_ref()
            .unwrap()
            .iter()
            .map(|p| (p.name.as_str(), p.optional))
            .collect()
    }

    #[test]
    fn methods() {
        let sig = parse("pass:surface(fn, opts)").unwrap();
        assert!(sig.method);
        assert_eq!(sig.path, ["pass", "surface"]);
        assert_eq!(sig.written, "pass:surface(fn, opts)");
        assert_eq!(names(&sig), [("fn", false), ("opts", false)]);
    }

    #[test]
    fn callbacks() {
        let sig = parse("function pipeline.draw(pass) end").unwrap();
        assert!(sig.function_keyword);
        assert_eq!(sig.written, "pipeline.draw(pass)");
        assert_eq!(sig.root(), "pipeline");
        assert_eq!(sig.member(), "draw");
    }

    #[test]
    fn optional_parameters() {
        let sig = parse("pass:scale(x, y?, [z], w = 1, ...)").unwrap();
        assert_eq!(
            names(&sig),
            [
                ("x", false),
                ("y", true),
                ("z", true),
                ("w", true),
                ("...", false)
            ]
        );
        assert_eq!(
            parse("pipeline.timeline.getTime()").unwrap().params,
            Some(vec![])
        );
    }

    #[test]
    fn fields() {
        let sig = parse("t.timeline.duration").unwrap();
        assert_eq!(sig.params, None);
        assert_eq!(sig.path, ["t", "timeline", "duration"]);
    }

    #[test]
    fn malformed() {
        assert!(
            parse("pass:surface(fn, opts")
                .unwrap_err()
                .contains("missing `)`")
        );
        assert!(parse("pass::surface()").is_err());
        assert!(parse("pass:a:b()").is_err());
        assert!(parse("f(1)").unwrap_err().contains("not a parameter name"));
        assert!(parse("function pipeline.draw").is_err());
        assert!(parse("pipeline.draw pass").is_err());
    }
}
