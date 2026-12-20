//! Reads what a chapter's `chapter.tex` says about the scene: its video
//! anchors (`\at{seconds}`, `\atsection{name}`), figures (`\pview[time=...]`
//! with their captions), headings and problems (`\pgproblem{name}`), so
//! `tests/demos.rs` can check them against the scene and
//! `examples/chapter_check.rs` can report on them. A line-based scan, not a
//! TeX parser: it only needs these few macros.

#![allow(dead_code)]

/// What an anchor names.
#[derive(Clone, Debug, PartialEq)]
pub enum Target {
    Time(f64),
    /// A section name and which of the sections called so it is (1-based:
    /// `\atsection[2]{name}`).
    Section(String, usize),
    /// Unreadable: the macro as written.
    Bad(String),
}

#[derive(Clone, Debug)]
pub struct Anchor {
    /// 1-based line.
    pub line: usize,
    /// Byte offset in the comment-free text.
    pub at: usize,
    pub target: Target,
}

#[derive(Clone, Debug)]
pub struct Figure {
    pub line: usize,
    pub at: usize,
    pub time: Option<f64>,
    pub caption: String,
}

#[derive(Clone, Debug)]
pub struct Heading {
    pub line: usize,
    pub at: usize,
    /// `section`, `subsection`, ...
    pub level: String,
    pub title: String,
}

/// A theorem-like block (`\begin{definition}`, `theorem`, `proof`, ...).
#[derive(Clone, Debug)]
pub struct Block {
    pub line: usize,
    pub at: usize,
    /// The environment name without a star: `definition`, `theorem`, ...
    pub kind: String,
}

/// Theorem-like environments the reader typesets (web/src/latex/theorems.ts).
pub const BLOCK_KINDS: &[&str] = &[
    "definition",
    "theorem",
    "proposition",
    "lemma",
    "corollary",
    "example",
    "remark",
    "note",
    "proof",
];

#[derive(Clone, Debug)]
pub struct Problem {
    pub line: usize,
    pub at: usize,
    pub name: String,
}

#[derive(Clone, Debug, Default)]
pub struct ChapterText {
    /// The source with `%` comments removed (same line structure).
    pub text: String,
    pub anchors: Vec<Anchor>,
    pub figures: Vec<Figure>,
    pub headings: Vec<Heading>,
    pub problems: Vec<Problem>,
    /// `\begin{exercise}` boxes, by line.
    pub exercises: Vec<(usize, usize)>,
    /// Theorem-like blocks in document order.
    pub blocks: Vec<Block>,
}

impl ChapterText {
    /// Whether the heading at `heading` starts a passage: only spaces, blank
    /// lines and `\label`s lie between it and the next anchor (the reader
    /// shows the anchor in the heading), or it is directly followed by such
    /// a heading (`\section{..}` then `\subsection{..}\atsection{..}`).
    pub fn heading_anchored(&self, heading: &Heading) -> bool {
        let Some(close) = group_end(&self.text, heading.at) else {
            return false;
        };
        let Some(anchor) = self.anchors.iter().find(|a| a.at >= close) else {
            return false;
        };
        let next_heading = self.headings.iter().find(|h| h.at >= close && h.at < anchor.at);
        if let Some(next) = next_heading {
            return only_labels(&self.text[close..next.at]) && self.heading_anchored(next);
        }
        only_labels(&self.text[close..anchor.at])
    }

    /// Where the passage starting at the anchor offset `start` ends: at the
    /// next anchor or, before that, at a heading without an anchor (text the
    /// video does not cover), as the reader does (web/src/demos/follow.ts
    /// `passageRanges`).
    pub fn passage_end(&self, start: usize) -> usize {
        let next = self
            .anchors
            .iter()
            .map(|a| a.at)
            .find(|&a| a > start)
            .unwrap_or(self.text.len());
        self.headings
            .iter()
            .filter(|h| h.at > start && h.at < next && !self.heading_anchored(h))
            .map(|h| h.at)
            .next()
            .unwrap_or(next)
    }
}

/// Whether `between` holds nothing but spaces and `\label{...}`s.
fn only_labels(between: &str) -> bool {
    let mut rest = between.to_string();
    while let Some(i) = rest.find("\\label{") {
        let end = rest[i..].find('}').map_or(rest.len(), |e| i + e + 1);
        rest.replace_range(i..end, "");
    }
    rest.trim().is_empty()
}

/// The offset after the title group of the sectioning command at `at`.
fn group_end(text: &str, at: usize) -> Option<usize> {
    let open = text[at..].find('{')? + at;
    group(text, open).map(|(_, end)| end)
}

/// The source without `%` comments; an escaped `\%` stays.
pub fn strip_comments(source: &str) -> String {
    source
        .lines()
        .map(|line| {
            let bytes = line.as_bytes();
            let cut =
                (0..bytes.len()).find(|&i| bytes[i] == b'%' && (i == 0 || bytes[i - 1] != b'\\'));
            cut.map_or(line, |i| &line[..i])
        })
        .collect::<Vec<_>>()
        .join("\n")
}

/// The `{...}` group starting at `start` (which must be `{`): its content and the offset after it.
fn group(text: &str, start: usize) -> Option<(String, usize)> {
    let bytes = text.as_bytes();
    if bytes.get(start) != Some(&b'{') {
        return None;
    }
    let mut depth = 0;
    for (i, &b) in bytes.iter().enumerate().skip(start) {
        match b {
            b'{' if i == start || bytes[i - 1] != b'\\' => depth += 1,
            b'}' if bytes[i - 1] != b'\\' => {
                depth -= 1;
                if depth == 0 {
                    return Some((text[start + 1..i].to_string(), i + 1));
                }
            }
            _ => {}
        }
    }
    None
}

fn skip_spaces(text: &str, mut i: usize) -> usize {
    while text
        .as_bytes()
        .get(i)
        .is_some_and(|b| *b == b' ' || *b == b'\t')
    {
        i += 1;
    }
    i
}

/// Offsets of `\name` followed by a non-letter, and the offset after the name.
fn macros(text: &str, name: &str) -> Vec<(usize, usize)> {
    let needle = format!("\\{name}");
    text.match_indices(needle.as_str())
        .map(|(i, _)| (i, i + needle.len()))
        .filter(|&(_, after)| {
            !text
                .as_bytes()
                .get(after)
                .is_some_and(|b| b.is_ascii_alphabetic())
        })
        .collect()
}

fn line_of(text: &str, at: usize) -> usize {
    text[..at].matches('\n').count() + 1
}

fn parse_seconds(value: &str) -> Option<f64> {
    let v = value.trim();
    if v.is_empty() || !v.chars().all(|c| c.is_ascii_digit() || c == '.') {
        return None;
    }
    v.parse().ok()
}

/// Macros that only format their argument; listings drop their names.
const FORMATTING: &[&str] = &[
    "emph",
    "textbf",
    "textit",
    "text",
    "mathrm",
    "mathbf",
    "tfrac",
    "frac",
    "dfrac",
    "cdot",
    "left",
    "right",
    "quad",
    "qquad",
    "label",
    "ref",
    "eqref",
    "bigl",
    "bigr",
    "displaystyle",
];

/// The source without display-math environments (`equation`, `align`, ... and starred forms).
fn without_displays(tex: &str) -> String {
    let mut out = String::new();
    let mut rest = tex;
    while let Some(start) = rest.find("\\begin{") {
        let name_end = rest[start + 7..].find('}').map(|e| start + 7 + e);
        let Some(name_end) = name_end else { break };
        let name = &rest[start + 7..name_end];
        let base = name.trim_end_matches('*');
        if ![
            "equation", "align", "gather", "multline", "alignat", "flalign",
        ]
        .contains(&base)
        {
            out.push_str(&rest[..=name_end]);
            rest = &rest[name_end + 1..];
            continue;
        }
        let close = format!("\\end{{{name}}}");
        out.push_str(&rest[..start]);
        rest = rest[start..]
            .find(&close)
            .map_or("", |e| &rest[start + e + close.len()..]);
    }
    out.push_str(rest);
    out
}

/// Macros whose arguments are names or options rather than prose.
const NON_PROSE: &[&str] = &[
    "label",
    "ref",
    "eqref",
    "begin",
    "end",
    "pview",
    "pgproblem",
    "at",
    "atsection",
    "usepackage",
    "documentclass",
];

/// One-line plain text of a TeX fragment, for listings.
pub fn plain(tex: &str) -> String {
    let mut out = String::new();
    let mut chars = tex.chars().peekable();
    while let Some(c) = chars.next() {
        match c {
            '\\' => {
                let mut name = String::new();
                while let Some(&n) = chars.peek() {
                    if n.is_ascii_alphabetic() {
                        name.push(n);
                        chars.next();
                    } else {
                        break;
                    }
                }
                if name.is_empty() {
                    chars.next();
                } else if !FORMATTING.contains(&name.as_str()) {
                    // Symbols read as their names: `2\pi r` lists as `2 pi r`.
                    out.push(' ');
                    out.push_str(&name);
                    out.push(' ');
                }
                if name == "label" || name == "ref" || name == "eqref" {
                    for n in chars.by_ref() {
                        if n == '}' {
                            break;
                        }
                    }
                }
            }
            '{' | '}' | '$' | '~' => {}
            '\n' | '\t' => out.push(' '),
            _ => out.push(c),
        }
    }
    out.split_whitespace().collect::<Vec<_>>().join(" ")
}

/// Words of running text in a TeX fragment: inline math counts as one word,
/// display math and macro names as none (their arguments count).
pub fn word_count(tex: &str) -> usize {
    let tex = &without_displays(tex);
    let mut text = String::new();
    let mut in_math = false;
    let mut chars = tex.chars().peekable();
    while let Some(c) = chars.next() {
        match c {
            '$' => {
                in_math = !in_math;
                if in_math {
                    text.push_str(" m ");
                }
            }
            _ if in_math => {}
            '\\' => {
                let mut name = String::new();
                while let Some(n) = chars.peek().copied().filter(char::is_ascii_alphabetic) {
                    name.push(n);
                    chars.next();
                }
                // A control symbol (`\$300`, `50\%`) is the character itself:
                // an escaped dollar must not open math.
                if name.is_empty() {
                    if let Some(symbol) = chars.next() {
                        text.push(if symbol == '\\' { ' ' } else { symbol });
                    }
                    continue;
                }
                // Arguments that are names, not prose: `\label{fig:x}`, `\begin{figure}`, `\pview[...]`.
                if NON_PROSE.contains(&name.as_str()) {
                    for (open, close) in [('[', ']'), ('{', '}')] {
                        if chars.peek() == Some(&open) {
                            for n in chars.by_ref() {
                                if n == close {
                                    break;
                                }
                            }
                        }
                    }
                }
                text.push(' ');
            }
            '{' | '}' | '[' | ']' => text.push(' '),
            _ => text.push(c),
        }
    }
    text.split_whitespace()
        .filter(|w| w.chars().any(|c| c.is_alphanumeric()))
        .count()
}

/// Scans a chapter's source.
pub fn scan(source: &str) -> ChapterText {
    let text = strip_comments(source);
    let mut chapter = ChapterText::default();
    for name in ["at", "atsection"] {
        for (at, after) in macros(&text, name) {
            let mut start = skip_spaces(&text, after);
            // `\atsection[n]{name}`: the n-th section of that name.
            let mut nth = Some(1);
            if name == "atsection" && text[start..].starts_with('[') {
                let close = text[start..].find(']').map_or(text.len(), |e| start + e);
                let count = text[start + 1..close].trim();
                nth = if count.is_empty() {
                    Some(1)
                } else {
                    count.parse().ok().filter(|&n| n > 0)
                };
                start = skip_spaces(&text, (close + 1).min(text.len()));
            }
            let arg = group(&text, start);
            let target = match (&arg, name, nth) {
                (Some((value, _)), "at", _) => parse_seconds(value)
                    .map_or_else(|| Target::Bad(format!("\\at{{{value}}}")), Target::Time),
                (Some((value, _)), _, Some(nth)) if !value.trim().is_empty() => {
                    Target::Section(value.trim().to_string(), nth)
                }
                (Some((value, _)), _, None) => {
                    Target::Bad(format!("\\atsection[...]{{{value}}} (a count from 1)"))
                }
                _ => Target::Bad(format!("\\{name} without a {{...}} argument")),
            };
            chapter.anchors.push(Anchor {
                line: line_of(&text, at),
                at,
                target,
            });
        }
    }
    chapter.anchors.sort_by_key(|a| a.at);

    for (at, after) in macros(&text, "pview") {
        let options = text[after..]
            .strip_prefix('[')
            .and_then(|rest| rest.find(']').map(|end| &rest[..end]));
        let time = options.and_then(|o| {
            o.split(',').find_map(|kv| {
                let (k, v) = kv.split_once('=')?;
                (k.trim() == "time").then(|| parse_seconds(v)).flatten()
            })
        });
        let caption = text[after..]
            .find("\\caption")
            .filter(|&c| text[after..after + c].find("\\end{figure}").is_none())
            .and_then(|c| group(&text, skip_spaces(&text, after + c + "\\caption".len())))
            .map(|(c, _)| plain(&c))
            .unwrap_or_default();
        chapter.figures.push(Figure {
            line: line_of(&text, at),
            at,
            time,
            caption,
        });
    }

    for level in ["section", "subsection", "subsubsection"] {
        for (at, after) in macros(&text, level) {
            let start = skip_spaces(&text, after);
            let start = if text.as_bytes().get(start) == Some(&b'*') {
                start + 1
            } else {
                start
            };
            if let Some((title, _)) = group(&text, start) {
                chapter.headings.push(Heading {
                    line: line_of(&text, at),
                    at,
                    level: level.to_string(),
                    title: plain(&title),
                });
            }
        }
    }
    chapter.headings.sort_by_key(|h| h.at);

    for (at, after) in macros(&text, "pgproblem") {
        if let Some((name, _)) = group(&text, skip_spaces(&text, after)) {
            chapter.problems.push(Problem {
                line: line_of(&text, at),
                at,
                name: name.trim().to_string(),
            });
        }
    }
    for (at, _) in text.match_indices("\\begin{exercise}") {
        chapter.exercises.push((line_of(&text, at), at));
    }
    for (at, _) in text.match_indices("\\begin{") {
        let rest = &text[at + 7..];
        let Some(close) = rest.find('}') else {
            continue;
        };
        let name = rest[..close].trim_end_matches('*');
        if BLOCK_KINDS.contains(&name) {
            chapter.blocks.push(Block {
                line: line_of(&text, at),
                at,
                kind: name.to_string(),
            });
        }
    }
    chapter.text = text;
    chapter
}

/// Section names compare by their words, ignoring case and spacing (as the reader does).
pub fn same_section(a: &str, b: &str) -> bool {
    let norm = |s: &str| {
        s.split_whitespace()
            .collect::<Vec<_>>()
            .join(" ")
            .to_lowercase()
    };
    norm(a) == norm(b)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn scans_anchors_figures_and_problems() {
        let tex = "\\section{Rings}\\label{sec:r}\n\\atsection{One ring}\n% \\at{99}\nText \\at{12.5} and \\at{x}.\n\\begin{figure}\n\\pview[time=40, width=0.8]\n\\caption{A ring of radius $r$.}\n\\end{figure}\n\\pgproblem{ring-sum}\n\\atsection{}\n";
        let c = scan(tex);
        let targets: Vec<_> = c
            .anchors
            .iter()
            .map(|a| (a.line, a.target.clone()))
            .collect();
        assert_eq!(
            targets,
            vec![
                (2, Target::Section("One ring".into(), 1)),
                (4, Target::Time(12.5)),
                (4, Target::Bad("\\at{x}".into())),
                (
                    10,
                    Target::Bad("\\atsection without a {...} argument".into())
                ),
            ]
        );
        assert_eq!(c.figures.len(), 1);
        assert_eq!(c.figures[0].time, Some(40.0));
        assert_eq!(c.figures[0].caption, "A ring of radius r.");
        assert_eq!(c.problems[0].name, "ring-sum");
        assert_eq!(c.headings[0].title, "Rings");
        assert_eq!(
            word_count("A ring of radius $r$, unrolled \\emph{flat}."),
            7
        );
        assert_eq!(
            scan("\\atsection[2]{A}\n\\atsection [ 3 ] {B} \\atsection[0]{C}")
                .anchors
                .into_iter()
                .map(|a| a.target)
                .collect::<Vec<_>>(),
            [
                Target::Section("A".into(), 2),
                Target::Section("B".into(), 3),
                Target::Bad("\\atsection[...]{C} (a count from 1)".into()),
            ]
        );
        assert_eq!(
            word_count("It costs \\$300, or 50\\% of \\$600 \\\\ said $x$ once."),
            10
        );
    }

    #[test]
    fn passages_end_at_headings_without_anchors() {
        let tex = "\\section{A}\\label{a}\n\\atsection{One}\nText.\n\\subsection{Proof}\nMore.\n\\section{S}\n\\subsection{B}\n\\atsection{Two}\nB.\n\\section*{Exercises}\n\\begin{exercise}x\\end{exercise}\n\\begin{theorem}[T]\\end{theorem}\\begin{proof}\\end{proof}\\begin{definition*}\\end{definition*}\n";
        let c = scan(tex);
        let anchored: Vec<bool> = c.headings.iter().map(|h| c.heading_anchored(h)).collect();
        assert_eq!(anchored, [true, false, true, true, false]);
        let proof = c.headings[1].at;
        assert_eq!(c.passage_end(c.anchors[0].at), proof);
        assert_eq!(c.passage_end(c.anchors[1].at), c.headings[4].at);
        let kinds: Vec<&str> = c.blocks.iter().map(|b| b.kind.as_str()).collect();
        assert_eq!(kinds, ["theorem", "proof", "definition"]);
    }
}
