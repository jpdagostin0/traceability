//! Turns Doxygen text into the Markdown the Docs page renders.
//!
//! `doxygen_bindgen::transform` does the Doxygen part. It knows nothing about
//! Markdown, so code is moved out of its way first, and rustdoc-only syntax
//! (intra-doc links, hidden code lines, top-level headings) is rewritten
//! afterwards.

use std::sync::LazyLock;

use regex::{Captures, Regex};

/// Characters that cannot appear in doc text, so placeholders never clash.
const OPEN: &str = "DOCGEN\u{2063}";
const CLOSE: &str = "\u{2063}";

static CODE_SPAN: LazyLock<Regex> =
    LazyLock::new(|| Regex::new(r"(`+)([^`]|[^`].*?[^`])(`+)").unwrap());
static PLACEHOLDER: LazyLock<Regex> =
    LazyLock::new(|| Regex::new(&format!("{OPEN}([bc])([0-9]+){CLOSE}")).unwrap());
static HEADING: LazyLock<Regex> = LazyLock::new(|| Regex::new(r"(?m)^(#{1,6})([ \t])").unwrap());
static BLANK_LINES: LazyLock<Regex> = LazyLock::new(|| Regex::new(r"\n{3,}").unwrap());
static PATH_LINK: LazyLock<Regex> =
    LazyLock::new(|| Regex::new(r"\[([^\[\]]+)\]\(([A-Za-z_][\w:<>]*(?:\(\))?!?)\)").unwrap());
static REF_LINK: LazyLock<Regex> =
    LazyLock::new(|| Regex::new(r"\[([^\[\]]+)\]\[([^\[\]]*)\]").unwrap());
static CODE_LINK: LazyLock<Regex> =
    LazyLock::new(|| Regex::new(r"\[(`[^`\[\]]+`)\]([^(\[:]|$)").unwrap());
static RUST_PATH_LINK: LazyLock<Regex> = LazyLock::new(|| {
    Regex::new(r"\[([A-Za-z_]\w*(?:::[A-Za-z_]\w*)+(?:\(\))?)\]([^(\[:]|$)").unwrap()
});
static LINK_DEFINITION: LazyLock<Regex> = LazyLock::new(|| {
    Regex::new(r"(?m)^\[[^\]]+\]:\s*[A-Za-z_][\w:<>]*(?:\(\))?!?[ \t]*\n?").unwrap()
});

/// Converts Doxygen text (which may contain Markdown fences) into Markdown.
/// Fences without a language get `default_lang`.
pub fn convert(text: &str, default_lang: &str) -> Result<String, String> {
    let mut blocks = Vec::new();
    let text = extract_blocks(text, default_lang, &mut blocks);
    let mut spans = Vec::new();
    let text = CODE_SPAN.replace_all(&text, |caps: &Captures| {
        if caps[1] != caps[3] {
            return caps[0].to_owned();
        }
        spans.push(caps[0].to_owned());
        format!("{OPEN}c{}{CLOSE}", spans.len() - 1)
    });

    let text = doxygen_bindgen::transform(&text).map_err(|err| err.to_string())?;

    let text = restore(&text, &[], &spans);
    let text = rustdoc_links(&text);
    let text = HEADING.replace_all(&text, |caps: &Captures| {
        let level = (caps[1].len() + 3).min(6);
        format!("{}{}", "#".repeat(level), &caps[2])
    });
    let text = restore(&text, &blocks, &[]);
    let text = BLANK_LINES.replace_all(&text, "\n\n");
    Ok(text.trim().to_owned())
}

/// Replaces fenced code blocks with placeholder paragraphs.
fn extract_blocks(text: &str, default_lang: &str, blocks: &mut Vec<String>) -> String {
    let mut out = Vec::new();
    let mut lines = text.lines();
    while let Some(line) = lines.next() {
        let trimmed = line.trim_start();
        let fence = ["```", "~~~"].into_iter().find(|f| trimmed.starts_with(f));
        let Some(fence) = fence else {
            out.push(line.to_owned());
            continue;
        };
        let lang = normalise_lang(trimmed[fence.len()..].trim(), default_lang);
        let mut code = Vec::new();
        for line in lines.by_ref() {
            if line.trim_start().starts_with(fence) {
                break;
            }
            code.push(line);
        }
        let code = dedent(&code);
        let code: Vec<_> = if lang == "rust" {
            code.into_iter()
                .filter(|l| l.trim() != "#" && !l.trim_start().starts_with("# "))
                .collect()
        } else {
            code
        };
        blocks.push(format!("```{lang}\n{}\n```", code.join("\n")));
        out.push(String::new());
        out.push(format!("{OPEN}b{}{CLOSE}", blocks.len() - 1));
        out.push(String::new());
    }
    out.join("\n")
}

fn dedent(lines: &[&str]) -> Vec<String> {
    let indent = lines
        .iter()
        .filter(|l| !l.trim().is_empty())
        .map(|l| l.len() - l.trim_start().len())
        .min()
        .unwrap_or(0);
    lines
        .iter()
        .map(|l| l.get(indent..).unwrap_or("").trim_end().to_owned())
        .collect()
}

/// rustdoc fence attributes (`no_run`, `ignore`, ...) mean Rust code.
fn normalise_lang(info: &str, default_lang: &str) -> String {
    let words: Vec<&str> = info
        .split([',', ' '])
        .map(str::trim)
        .filter(|w| !w.is_empty())
        .collect();
    let rustdoc = [
        "rust",
        "no_run",
        "ignore",
        "should_panic",
        "compile_fail",
        "test_harness",
    ];
    match words.first() {
        None => default_lang.to_owned(),
        Some(_)
            if words
                .iter()
                .any(|w| rustdoc.contains(w) || w.starts_with("edition")) =>
        {
            "rust".to_owned()
        }
        Some(lang) => match *lang {
            "rs" => "rust".to_owned(),
            other => other.to_owned(),
        },
    }
}

fn restore(text: &str, blocks: &[String], spans: &[String]) -> String {
    PLACEHOLDER
        .replace_all(text, |caps: &Captures| {
            let index: usize = caps[2].parse().unwrap();
            let list = if &caps[1] == "b" { blocks } else { spans };
            list.get(index)
                .cloned()
                .unwrap_or_else(|| caps[0].to_owned())
        })
        .into_owned()
}

/// Intra-doc links have no target on the Docs page: keep their text.
fn rustdoc_links(text: &str) -> String {
    let text = LINK_DEFINITION.replace_all(text, "");
    let text = PATH_LINK.replace_all(&text, "$1");
    let text = REF_LINK.replace_all(&text, "$1");
    let text = CODE_LINK.replace_all(&text, "$1$2");
    RUST_PATH_LINK.replace_all(&text, "`$1`$2").into_owned()
}

static EMPHASIS: LazyLock<Regex> = LazyLock::new(|| {
    Regex::new(r"(^|[^\w])(\*\*|__|\*|_)([^*_\s](?:[^*_]*[^*_\s])?)(\*\*|__|\*|_)").unwrap()
});
static LINK: LazyLock<Regex> = LazyLock::new(|| Regex::new(r"\[([^\[\]]*)\]\([^)]*\)").unwrap());

/// One line of plain text from Markdown: no code ticks, emphasis or links.
pub fn plain(markdown: &str) -> String {
    let text = LINK.replace_all(markdown, "$1");
    let text = EMPHASIS.replace_all(&text, |caps: &Captures| {
        if caps[2] == caps[4] {
            format!("{}{}", &caps[1], &caps[3])
        } else {
            caps[0].to_owned()
        }
    });
    let text = CODE_SPAN.replace_all(&text, |caps: &Captures| {
        if caps[1] == caps[3] {
            caps[2].trim().to_owned()
        } else {
            caps[0].to_owned()
        }
    });
    text.split_whitespace().collect::<Vec<_>>().join(" ")
}

/// Splits the first sentence off a paragraph: `("Does x.", "More.")`.
pub fn first_sentence(paragraph: &str) -> (String, String) {
    let chars: Vec<(usize, char)> = paragraph.char_indices().collect();
    let mut in_code = false;
    for (i, &(pos, c)) in chars.iter().enumerate() {
        if c == '`' {
            in_code = !in_code;
        }
        if in_code || !matches!(c, '.' | '!' | '?') {
            continue;
        }
        let next = chars.get(i + 1).map(|&(_, c)| c);
        if !next.is_none_or(char::is_whitespace) {
            continue;
        }
        let head = &paragraph[..pos + 1];
        let lower = head.to_lowercase();
        if ["e.g.", "i.e.", "etc.", "vs."]
            .iter()
            .any(|abbr| lower.ends_with(abbr))
        {
            continue;
        }
        return (
            head.trim().to_owned(),
            paragraph[pos + 1..].trim().to_owned(),
        );
    }
    (paragraph.trim().to_owned(), String::new())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn doxygen_commands_become_markdown() {
        let md = convert("Uses @p x and @b bold here.\n@note Careful.", "lua").unwrap();
        assert_eq!(md, "Uses `x` and **bold** here.\n> **Note** Careful.");
    }

    #[test]
    fn code_survives_transform() {
        let text = "Call it:\n```lua\nif a then\n  pass:label(0, 0, '$\\\\pi$') -- @param\nend\n```\nThen `@lua` and `a\\b`.";
        let md = convert(text, "lua").unwrap();
        assert_eq!(
            md,
            "Call it:\n\n```lua\nif a then\n  pass:label(0, 0, '$\\\\pi$') -- @param\nend\n```\n\nThen `@lua` and `a\\b`."
        );
    }

    #[test]
    fn rustdoc_isms_are_rewritten() {
        let text = "See [`Runtime`] and [the frame](crate::Frame), [Self::new], [`x`][y].\n\n\
                    # Examples\n\n```no_run\n# use x::y;\nlet a = 1;\n```\n\n[y]: crate::y";
        let md = convert(text, "rust").unwrap();
        assert_eq!(
            md,
            "See `Runtime` and the frame, `Self::new`, `x`.\n\n#### Examples\n\n```rust\nlet a = 1;\n```"
        );
    }

    #[test]
    fn real_links_are_kept() {
        let md = convert("[LÖVR](https://lovr.org) and [0, 1].", "lua").unwrap();
        assert_eq!(md, "[LÖVR](https://lovr.org) and [0, 1].");
    }

    #[test]
    fn see_also_is_a_small_heading() {
        let md = convert("Text.\n@see pipeline.timeline.get", "lua").unwrap();
        assert_eq!(md, "Text.\n\n#### See also\n\n> `pipeline.timeline.get`");
    }

    #[test]
    fn plain_strips_markup() {
        assert_eq!(
            plain("Answers a `ScriptRequest`\n**now** with [links](x) and snake_case_names."),
            "Answers a ScriptRequest now with links and snake_case_names."
        );
    }

    #[test]
    fn first_sentences() {
        assert_eq!(
            first_sentence("Does x. Then y."),
            ("Does x.".into(), "Then y.".into())
        );
        assert_eq!(
            first_sentence("Uses `a.b`, e.g. this one. Rest"),
            ("Uses `a.b`, e.g. this one.".into(), "Rest".into())
        );
        assert_eq!(
            first_sentence("No full stop"),
            ("No full stop".into(), String::new())
        );
        assert_eq!(
            first_sentence("Version 1.5 works."),
            ("Version 1.5 works.".into(), String::new())
        );
    }
}
