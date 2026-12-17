//! Keyframed tracks: named scalars animated over the timeline.

/// How a keyframe is approached from the previous one.
#[derive(Clone, Copy, Debug, Default, PartialEq, Eq)]
pub enum Easing {
    /// Constant speed.
    #[default]
    Linear,
    /// Holds the previous value until the keyframe is reached.
    Step,
    /// Accelerates, then decelerates (smoothstep).
    Smooth,
    /// Accelerates from the previous keyframe (quadratic).
    In,
    /// Decelerates into this keyframe (quadratic).
    Out,
}

impl Easing {
    /// Every easing with the name scripts use for it.
    pub const NAMES: [(&'static str, Easing); 5] = [
        ("linear", Easing::Linear),
        ("step", Easing::Step),
        ("smooth", Easing::Smooth),
        ("in", Easing::In),
        ("out", Easing::Out),
    ];

    /// Looks an easing up by its script name.
    pub fn from_name(name: &str) -> Option<Easing> {
        Self::NAMES
            .iter()
            .find(|(n, _)| *n == name)
            .map(|(_, e)| *e)
    }

    /// Maps linear progress `s` in `[0, 1]` to eased progress.
    pub fn apply(self, s: f64) -> f64 {
        match self {
            Easing::Linear => s,
            Easing::Step => {
                if s >= 1.0 {
                    1.0
                } else {
                    0.0
                }
            }
            Easing::Smooth => s * s * (3.0 - 2.0 * s),
            Easing::In => s * s,
            Easing::Out => 1.0 - (1.0 - s) * (1.0 - s),
        }
    }
}

/// One point of a track.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct Keyframe {
    /// Seconds from the start of the timeline.
    pub time: f64,
    /// Value the track reaches at `time`.
    pub value: f64,
    /// How this keyframe is approached from the previous one.
    pub easing: Easing,
}

/// A named scalar animated over the timeline.
#[derive(Clone, Debug, PartialEq)]
pub struct Track {
    /// Unique among the script's tracks.
    pub name: String,
    /// Display unit, possibly empty.
    pub unit: String,
    /// Sorted by time, never empty.
    keyframes: Vec<Keyframe>,
}

impl Track {
    /// Builds a track; keyframes are sorted by time, ties keep their order.
    ///
    /// Returns `None` when `keyframes` is empty.
    pub fn new(name: String, unit: String, mut keyframes: Vec<Keyframe>) -> Option<Track> {
        if keyframes.is_empty() {
            return None;
        }
        keyframes.sort_by(|a, b| a.time.total_cmp(&b.time));
        Some(Track {
            name,
            unit,
            keyframes,
        })
    }

    /// The keyframes in time order.
    pub fn keyframes(&self) -> &[Keyframe] {
        &self.keyframes
    }

    /// Value at `time`; holds the end values outside the keyframe range.
    pub fn value(&self, time: f64) -> f64 {
        let next = self.keyframes.partition_point(|k| k.time <= time);
        let Some(to) = self.keyframes.get(next) else {
            return self.keyframes.last().map_or(0.0, |k| k.value);
        };
        let Some(from) = next.checked_sub(1).and_then(|i| self.keyframes.get(i)) else {
            return to.value;
        };
        // `from.time <= time < to.time`, so the span is positive.
        let s = (time - from.time) / (to.time - from.time);
        from.value + (to.value - from.value) * to.easing.apply(s)
    }
}

#[cfg(test)]
mod tests {
    use super::*;

    fn key(time: f64, value: f64, easing: Easing) -> Keyframe {
        Keyframe {
            time,
            value,
            easing,
        }
    }

    fn track(keys: Vec<Keyframe>) -> Track {
        Track::new("t".into(), String::new(), keys).unwrap()
    }

    #[test]
    fn holds_end_values() {
        let t = track(vec![
            key(1.0, 2.0, Easing::Linear),
            key(3.0, 6.0, Easing::Linear),
        ]);
        assert_eq!(t.value(-5.0), 2.0);
        assert_eq!(t.value(1.0), 2.0);
        assert_eq!(t.value(3.0), 6.0);
        assert_eq!(t.value(99.0), 6.0);
        assert_eq!(t.value(2.0), 4.0);
    }

    #[test]
    fn single_keyframe_is_constant() {
        let t = track(vec![key(4.0, 7.0, Easing::Smooth)]);
        assert_eq!(t.value(0.0), 7.0);
        assert_eq!(t.value(10.0), 7.0);
    }

    #[test]
    fn easings_shape_the_approach() {
        let at =
            |easing| track(vec![key(0.0, 0.0, Easing::Linear), key(1.0, 1.0, easing)]).value(0.25);
        assert_eq!(at(Easing::Linear), 0.25);
        assert_eq!(at(Easing::Step), 0.0);
        assert!((at(Easing::Smooth) - 0.15625).abs() < 1e-12);
        assert_eq!(at(Easing::In), 0.0625);
        assert_eq!(at(Easing::Out), 0.4375);
    }

    #[test]
    fn step_jumps_at_the_keyframe() {
        let t = track(vec![
            key(0.0, 1.0, Easing::Linear),
            key(2.0, 5.0, Easing::Step),
        ]);
        assert_eq!(t.value(1.999), 1.0);
        assert_eq!(t.value(2.0), 5.0);
    }

    #[test]
    fn sorts_keyframes() {
        let t = track(vec![
            key(2.0, 4.0, Easing::Linear),
            key(0.0, 0.0, Easing::Linear),
        ]);
        assert_eq!(t.keyframes()[0].time, 0.0);
        assert_eq!(t.value(1.0), 2.0);
    }

    #[test]
    fn rejects_empty_tracks() {
        assert!(Track::new("t".into(), String::new(), Vec::new()).is_none());
    }

    #[test]
    fn names_round_trip() {
        for (name, easing) in Easing::NAMES {
            assert_eq!(Easing::from_name(name), Some(easing));
        }
        assert_eq!(Easing::from_name("bounce"), None);
    }
}
