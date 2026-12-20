//! Text and TeX as filled glyph outlines.
//!
//! A renderer turns TeX into SVG path data: in the browser, MathJax in the
//! script worker (`web/src/engine/tex.ts`) through a wasm import; elsewhere
//! whatever [`set_renderer`] installs. Without one, or when TeX fails, text
//! has no outlines and its size is estimated, so layouts still work.

use std::cell::RefCell;
use std::collections::HashMap;
use std::rc::Rc;

use lyon_tessellation::math::{Point, point};
use lyon_tessellation::path::Path;
use lyon_tessellation::path::path::Builder;
use svgtypes::{SimplePathSegment, SimplifyingPathParser};

use super::fill::{Triangles, fill_path};

/// Turns inline TeX into outlines, `None` when it cannot: one line per
/// path, `a b c d e f` (an SVG `matrix` mapping the path into em units, y
/// up, baseline at `y = 0`), a tab, and SVG path data; then, for paths that
/// `\color` coloured, a tab and the CSS colour.
pub type Renderer = Box<dyn Fn(&str) -> Option<String>>;

/// Most distinct texts kept tessellated; the cache starts over beyond.
const CACHE_LIMIT: usize = 4096;
/// Flattening tolerance of glyph curves, in em.
const TOLERANCE: f32 = 0.004;

/// The outlines of one text, in em units with the baseline at `y = 0`.
#[derive(Debug, Default, PartialEq)]
pub struct TextShape {
    pub triangles: Triangles,
    /// Lower-left corner of the bounding box.
    pub min: [f64; 2],
    /// Upper-right corner of the bounding box.
    pub max: [f64; 2],
}

impl TextShape {
    pub fn width(&self) -> f64 {
        self.max[0] - self.min[0]
    }

    pub fn height(&self) -> f64 {
        self.max[1] - self.min[1]
    }
}

thread_local! {
    static RENDERER: RefCell<Option<Renderer>> = const { RefCell::new(None) };
    static CACHE: RefCell<HashMap<String, Rc<TextShape>>> = RefCell::new(HashMap::new());
}

/// Installs the TeX renderer, dropping every cached text.
pub fn set_renderer(renderer: Option<Renderer>) {
    RENDERER.with(|r| *r.borrow_mut() = renderer);
    CACHE.with(|c| c.borrow_mut().clear());
}

/// `text` as inline TeX: `$...$` runs are math, the rest is `\text`, with
/// TeX's special characters escaped. `\$` is a literal dollar.
pub fn to_tex(text: &str) -> String {
    let mut tex = String::new();
    let mut run = String::new();
    let mut math = false;
    let flush = |tex: &mut String, run: &mut String, math: bool| {
        if run.is_empty() {
            return;
        }
        if math {
            tex.push('{');
            tex.push_str(run);
            tex.push('}');
        } else {
            tex.push_str("\\text{");
            for c in run.chars() {
                match c {
                    // MathJax's text mode has no `\textbackslash`.
                    '\\' => tex.push_str("$\\backslash$"),
                    '{' | '}' | '#' | '%' | '&' | '_' | '$' => {
                        tex.push('\\');
                        tex.push(c);
                    }
                    '^' => tex.push_str("\\^{}"),
                    '~' => tex.push_str("\\~{}"),
                    c => tex.push(c),
                }
            }
            tex.push('}');
        }
        run.clear();
    };
    let mut chars = text.chars().peekable();
    while let Some(c) = chars.next() {
        match c {
            '\\' if chars.peek() == Some(&'$') => {
                chars.next();
                if math {
                    run.push_str("\\$");
                } else {
                    run.push('$');
                }
            }
            '$' => {
                flush(&mut tex, &mut run, math);
                math = !math;
            }
            c => run.push(c),
        }
    }
    if math {
        // An unclosed `$` is shown as typed.
        run.insert(0, '$');
        math = false;
    }
    flush(&mut tex, &mut run, math);
    tex
}

/// The outlines of `text` (with `$...$` TeX), tessellated once and cached.
pub fn shape(text: &str) -> Rc<TextShape> {
    if let Some(found) = CACHE.with(|c| c.borrow().get(text).cloned()) {
        return found;
    }
    let data = RENDERER.with(|r| r.borrow().as_ref().and_then(|render| render(&to_tex(text))));
    // Without outlines the text may still be waiting for glyphs: ask again next time.
    let Some(shape) = data.and_then(|d| outlines(&d)) else {
        return Rc::new(estimate(text));
    };
    let shape = Rc::new(shape);
    CACHE.with(|c| {
        let mut cache = c.borrow_mut();
        if cache.len() >= CACHE_LIMIT {
            cache.clear();
        }
        cache.insert(text.to_owned(), Rc::clone(&shape));
    });
    shape
}

/// Tessellates the renderer's transformed paths; `None` when they hold no
/// area or do not parse. Paths of one colour fill together, so the non-zero
/// rule still cuts the holes of their glyphs. Transparent paths
/// (`\\textcolor{transparent}{...}`) take their place in the layout but
/// have no ink: a text that is all transparent is empty.
fn outlines(data: &str) -> Option<TextShape> {
    let mut groups: Vec<(Option<[f32; 3]>, Builder)> = Vec::new();
    let mut hidden = false;
    for line in data.lines().filter(|l| !l.trim().is_empty()) {
        let mut fields = line.split('\t');
        let (matrix, d) = (fields.next()?, fields.next()?);
        let color = fields.next();
        if color.is_some_and(transparent) {
            hidden = true;
            continue;
        }
        let tint = color.and_then(css_color);
        let m: Vec<f64> = matrix
            .split_whitespace()
            .map(str::parse)
            .collect::<Result<_, _>>()
            .ok()?;
        let &[a, b, c, dd, e, f] = m.as_slice() else {
            return None;
        };
        let at = |x: f64, y: f64| point((a * x + c * y + e) as f32, (b * x + dd * y + f) as f32);
        let group = match groups.iter().position(|(t, _)| *t == tint) {
            Some(i) => i,
            None => {
                groups.push((tint, Path::builder()));
                groups.len() - 1
            }
        };
        add_path(&mut groups[group].1, d, at)?;
    }
    let mut triangles = Triangles::default();
    for (tint, builder) in groups {
        triangles.append(fill_path(&builder.build(), TOLERANCE), tint);
    }
    let Some(&first) = triangles.vertices.first() else {
        return hidden.then(TextShape::default);
    };
    let (min, max) = triangles
        .vertices
        .iter()
        .fold((first, first), |(lo, hi), p| {
            (
                [lo[0].min(p[0]), lo[1].min(p[1])],
                [hi[0].max(p[0]), hi[1].max(p[1])],
            )
        });
    Some(TextShape {
        min: min.map(f64::from),
        max: max.map(f64::from),
        triangles,
    })
}

/// Whether a CSS colour is fully transparent.
fn transparent(text: &str) -> bool {
    text.trim()
        .parse::<svgtypes::Color>()
        .is_ok_and(|c| c.alpha == 0)
}

/// A CSS colour as sRGB components; `None` for anything else.
fn css_color(text: &str) -> Option<[f32; 3]> {
    let color: svgtypes::Color = text.trim().parse().ok()?;
    Some([color.red, color.green, color.blue].map(|v| f32::from(v) / 255.0))
}

/// Adds SVG path data to `builder`, mapping every point through `at`.
fn add_path(builder: &mut Builder, data: &str, at: impl Fn(f64, f64) -> Point) -> Option<()> {
    let mut open = false;
    let mut start = at(0.0, 0.0);
    for segment in SimplifyingPathParser::from(data) {
        let segment = segment.ok()?;
        match segment {
            SimplePathSegment::MoveTo { x, y } => {
                if open {
                    builder.end(true);
                }
                start = at(x, y);
                builder.begin(start);
                open = true;
                continue;
            }
            SimplePathSegment::ClosePath => {
                if open {
                    builder.end(true);
                }
                open = false;
                continue;
            }
            _ => {}
        }
        // Drawing on after a close starts from the last move, as SVG does.
        if !open {
            builder.begin(start);
            open = true;
        }
        match segment {
            SimplePathSegment::LineTo { x, y } => {
                builder.line_to(at(x, y));
            }
            SimplePathSegment::Quadratic { x1, y1, x, y } => {
                builder.quadratic_bezier_to(at(x1, y1), at(x, y));
            }
            SimplePathSegment::CurveTo {
                x1,
                y1,
                x2,
                y2,
                x,
                y,
            } => {
                builder.cubic_bezier_to(at(x1, y1), at(x2, y2), at(x, y));
            }
            SimplePathSegment::MoveTo { .. } | SimplePathSegment::ClosePath => {}
        }
    }
    if open {
        builder.end(true);
    }
    Some(())
}

/// A box of roughly the text's size, for layout without outlines: half an
/// em per character (command names included), braces, spaces and `$`
/// skipped, and the characters of `\\phantom{...}` and
/// `\\textcolor{transparent}{...}` taking space without ink.
fn estimate(text: &str) -> TextShape {
    let mut x = 0.0;
    let mut ink: Option<(f64, f64)> = None;
    // Brace depths at which a hidden group opened.
    let mut hidden: Vec<usize> = Vec::new();
    let mut depth = 0;
    let mut chars = text.chars().peekable();
    while let Some(c) = chars.next() {
        match c {
            '\\' => {
                let mut name = String::new();
                while let Some(&n) = chars.peek().filter(|n| n.is_ascii_alphabetic()) {
                    name.push(n);
                    chars.next();
                }
                let hides = match name.as_str() {
                    "phantom" => true,
                    // Style switches (`m.Tex` starts with `\\displaystyle`) draw nothing.
                    "displaystyle" | "textstyle" | "scriptstyle" | "scriptscriptstyle" => false,
                    "textcolor" if chars.peek() == Some(&'{') => {
                        let color: String =
                            chars.by_ref().skip(1).take_while(|&c| c != '}').collect();
                        color.trim() == "transparent"
                    }
                    _ => {
                        for _ in name.chars() {
                            advance(&mut x, &mut ink, hidden.is_empty());
                        }
                        false
                    }
                };
                if hides && chars.peek() == Some(&'{') {
                    chars.next();
                    depth += 1;
                    hidden.push(depth);
                }
            }
            '{' => depth += 1,
            '}' => {
                if hidden.last() == Some(&depth) {
                    hidden.pop();
                }
                depth = depth.saturating_sub(1);
            }
            '$' => {}
            c if c.is_whitespace() => {}
            _ => advance(&mut x, &mut ink, hidden.is_empty()),
        }
    }
    let (lo, hi) = ink.unwrap_or((0.0, 0.0));
    TextShape {
        triangles: Triangles::default(),
        min: [lo, 0.0],
        max: [hi, 0.7],
    }
}

/// Moves the estimate's pen half an em on, inking the step when `visible`.
fn advance(x: &mut f64, ink: &mut Option<(f64, f64)>, visible: bool) {
    if visible {
        let (lo, _) = ink.unwrap_or((*x, *x));
        *ink = Some((lo, *x + 0.5));
    }
    *x += 0.5;
}
