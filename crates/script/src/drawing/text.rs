//! Text and TeX as filled glyph outlines.
//!
//! A renderer turns TeX into SVG path data: in the browser, MathJax in the
//! script worker (`web/src/engine/tex.ts`) through a wasm import; elsewhere
//! whatever [`set_renderer`] installs. Without one, or when TeX fails, text
//! has no outlines and its size is estimated, so layouts still work.

use std::cell::RefCell;
use std::collections::HashMap;
use std::rc::Rc;

use lyon_tessellation::math::point;
use lyon_tessellation::path::Path;
use svgtypes::{SimplePathSegment, SimplifyingPathParser};

use super::fill::{Triangles, fill_path};

/// Turns inline TeX into SVG path data in em units, y up, the baseline at
/// `y = 0` and the text starting at `x = 0`; `None` when it cannot.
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
                    '\\' => tex.push_str("\\textbackslash "),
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
    let shape = Rc::new(
        data.and_then(|d| outlines(&d))
            .unwrap_or_else(|| estimate(text)),
    );
    CACHE.with(|c| {
        let mut cache = c.borrow_mut();
        if cache.len() >= CACHE_LIMIT {
            cache.clear();
        }
        cache.insert(text.to_owned(), Rc::clone(&shape));
    });
    shape
}

/// Tessellates SVG path data; `None` when it holds no area.
fn outlines(data: &str) -> Option<TextShape> {
    let mut builder = Path::builder();
    let mut open = false;
    let mut start = point(0.0, 0.0);
    for segment in SimplifyingPathParser::from(data) {
        let at = |x: f64, y: f64| point(x as f32, y as f32);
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
    let triangles = fill_path(&builder.build(), TOLERANCE);
    let first = *triangles.vertices.first()?;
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

/// A box of roughly the text's size, for layout without outlines.
fn estimate(text: &str) -> TextShape {
    let visible = text
        .chars()
        .filter(|c| !matches!(c, '$' | '\\' | '{' | '}'))
        .count();
    TextShape {
        triangles: Triangles::default(),
        min: [0.0, 0.0],
        max: [0.5 * visible as f64, 0.7],
    }
}
