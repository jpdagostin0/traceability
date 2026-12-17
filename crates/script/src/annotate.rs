//! Automatic annotations: callouts naming each shape with its dimensions.

use std::fmt::Write;

use glam::Vec3;

use crate::frame::{Callout, Frame};

/// What automatic annotation shows (`t.annotations`, `pl:autoAnnotate`).
#[derive(Clone, Debug, PartialEq)]
pub struct AutoOptions {
    /// @brief Most shapes automatic annotation labels, largest first.
    ///
    /// @lua Config.annotations.limit
    /// @return `integer` Defaults to `6`; at most 100.
    pub limit: u32,

    /// @brief Whether automatic annotation adds the total volume.
    ///
    /// @lua Config.annotations.volume
    /// @return `boolean` Defaults to `true`.
    pub volume: bool,

    /// @brief Whether automatic annotation adds each shape's bounding box size.
    ///
    /// @lua Config.annotations.bounds
    /// @return `boolean` Defaults to `false`.
    pub bounds: bool,

    /// @brief Length unit of automatic annotations.
    ///
    /// Empty means the first track's unit with any `²` or `³` removed, so a
    /// `volume` track in `cm³` gives `cm`.
    ///
    /// @lua Config.annotations.unit
    /// @return `string` Defaults to `''`.
    pub unit: String,
}

impl Default for AutoOptions {
    fn default() -> AutoOptions {
        AutoOptions {
            limit: 6,
            volume: true,
            bounds: false,
            unit: String::new(),
        }
    }
}

/// The length unit a track unit implies: `cm³` -> `cm`, `u^2` -> `u`.
pub fn length_unit(unit: &str) -> &str {
    let unit = unit.trim();
    for suffix in ["³", "²", "^3", "^2"] {
        if let Some(base) = unit.strip_suffix(suffix) {
            return base.trim_end();
        }
    }
    unit
}

/// `x` with three significant digits and no trailing zeros.
pub fn number(x: f64) -> String {
    if x == 0.0 || !x.is_finite() {
        return format!("{x}");
    }
    let digits = (2 - x.abs().log10().floor() as i32).clamp(0, 6) as usize;
    let text = format!("{x:.digits$}");
    if text.contains('.') {
        text.trim_end_matches('0').trim_end_matches('.').to_owned()
    } else {
        text
    }
}

/// TeX for one dimension: `$r = 1.2$`.
fn dimension(name: &str, value: f64) -> String {
    format!("${name} = {}$", number(value))
}

fn with_unit(text: String, unit: &str) -> String {
    if unit.is_empty() {
        text
    } else {
        format!("{text} {unit}")
    }
}

/// Appends callouts for the shapes of `frame` to its callouts.
///
/// Shapes are taken largest first, up to `options.limit`. Each callout is
/// anchored on top of its shape and floats up and away from the middle of
/// the scene, fanned out so shapes sharing a centre do not share a spot.
pub fn annotate(frame: &mut Frame, options: &AutoOptions, unit: &str) {
    let Some((lo, hi)) = frame.shapes.iter().map(|s| (Vec3::from(s.min), Vec3::from(s.max))).reduce(
        |(lo, hi), (a, b)| (lo.min(a), hi.max(b)),
    ) else {
        return;
    };
    let centre = (lo + hi) / 2.0;
    let radius = ((hi - lo).length() / 2.0).max(1e-3);
    let size = |s: &crate::frame::Shape| (Vec3::from(s.max) - Vec3::from(s.min)).length();
    let mut order: Vec<usize> = (0..frame.shapes.len()).collect();
    order.sort_by(|&a, &b| size(&frame.shapes[b]).total_cmp(&size(&frame.shapes[a])));
    order.truncate(options.limit as usize);
    order.sort_unstable();

    for (k, &index) in order.iter().enumerate() {
        let shape = &frame.shapes[index];
        let (min, max) = (Vec3::from(shape.min), Vec3::from(shape.max));
        let middle = (min + max) / 2.0;
        let anchor = Vec3::new(middle.x, max.y, middle.z);
        let away = Vec3::new(anchor.x - centre.x, 0.0, anchor.z - centre.z);
        let direction = if away.length() > radius * 0.05 {
            away.normalize()
        } else {
            // Golden-angle fan for shapes on the scene's axis.
            let angle = 0.6 + k as f32 * 2.4;
            Vec3::new(angle.cos(), 0.0, -angle.sin())
        };
        let offset = direction * radius * 0.35 + Vec3::Y * radius * (0.3 + 0.12 * k as f32);

        let mut text = shape.name.clone();
        if shape.name != shape.kind {
            let _ = write!(text, " ({})", shape.kind);
        }
        let dims: Vec<String> = shape
            .dimensions
            .iter()
            .map(|&(name, value)| dimension(name, value))
            .collect();
        if !dims.is_empty() {
            text = with_unit(format!("{text}: {}", dims.join(", ")), unit);
        }
        if options.bounds {
            let extent = max - min;
            let bounds = format!(
                "${} \\times {} \\times {}$",
                number(extent.x.into()),
                number(extent.y.into()),
                number(extent.z.into())
            );
            text = with_unit(format!("{text}; {bounds}"), unit);
        }
        frame.callouts.push(Callout {
            anchor: anchor.to_array(),
            offset: Some(offset.to_array()),
            text,
            color: None,
            auto: true,
        });
    }

    if options.volume && frame.volume > 0.0 {
        let unit = if unit.is_empty() {
            String::new()
        } else {
            format!("{unit}³")
        };
        frame.callouts.push(Callout {
            anchor: [centre.x, hi.y, centre.z],
            offset: Some([0.0, radius * 0.9, 0.0]),
            text: with_unit(dimension("V", frame.volume), &unit),
            color: None,
            auto: true,
        });
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn formats_numbers_compactly() {
        assert_eq!(number(1.2), "1.2");
        assert_eq!(number(0.41234), "0.412");
        assert_eq!(number(1234.6), "1235");
        assert_eq!(number(2.0), "2");
        assert_eq!(number(0.0), "0");
    }

    #[test]
    fn derives_length_units() {
        assert_eq!(length_unit("u³"), "u");
        assert_eq!(length_unit("cm^2"), "cm");
        assert_eq!(length_unit("mm"), "mm");
        assert_eq!(length_unit(""), "");
    }
}
