//! Post-processing for the narration voice, run in the Piper worker.
//!
//! [`reshape_pitch`] keeps a recording's words and timing and changes only
//! its pitch: WORLD analyses it (F0 by Harvest, spectral envelope by
//! CheapTrick, aperiodicity by D4C) and resynthesises it from a transformed
//! F0 contour. Per voiced frame, in semitones,
//! `st' = target_median + (st - speaker_median) * k`, i.e.
//! `f0' = target_median_hz * (f0 / speaker_median_hz)^k`: the speaker's
//! typical pitch moves to the target's and `k` widens or narrows the range.

#[cfg(target_arch = "wasm32")]
mod allocator;
pub mod world;

pub use world::Estimator;

/// A fixed pitch mapping: from a speaker's median F0 to a target median, scaling the range by `k`.
#[derive(Clone, Copy, Debug, PartialEq)]
pub struct PitchMap {
    pub speaker_median_hz: f64,
    pub target_median_hz: f64,
    pub k: f64,
}

impl PitchMap {
    /// The new F0 for `f0` Hz; unvoiced frames (0) stay unvoiced.
    pub fn apply(&self, f0: f64) -> f64 {
        if f0 <= 0.0 {
            return 0.0;
        }
        self.target_median_hz * (f0 / self.speaker_median_hz).powf(self.k)
    }
}

/// Fewer samples than this (a few ms) pass through unchanged: too short to analyse.
const MIN_SAMPLES: usize = 256;

/// `samples` (mono, `sample_rate` Hz) with its pitch remapped by `map`; same length.
/// Peaks above full scale are scaled back under it.
pub fn reshape(samples: &[f32], sample_rate: u32, map: PitchMap, estimator: Estimator) -> Vec<f32> {
    if samples.len() < MIN_SAMPLES {
        return samples.to_vec();
    }
    let fs = i32::try_from(sample_rate).expect("sample rate");
    let x: Vec<f64> = samples.iter().map(|&s| f64::from(s)).collect();
    let contour = world::f0(&x, fs, estimator);
    let (envelope, aperiodicity, fft_size) = world::analyse(&x, fs, &contour);
    let f0: Vec<f64> = contour.f0.iter().map(|&f| map.apply(f)).collect();
    let y = world::synthesise(&f0, &envelope, &aperiodicity, fft_size, fs, samples.len());
    let peak = y.iter().fold(1.0f64, |peak, s| peak.max(s.abs()));
    y.iter().map(|&s| (s / peak) as f32).collect()
}

/// The browser entry point: [`reshape`] with Harvest, or Dio + StoneMask when `fast`.
#[cfg(target_arch = "wasm32")]
#[wasm_bindgen::prelude::wasm_bindgen]
pub fn reshape_pitch(
    samples: &[f32],
    sample_rate: u32,
    speaker_median_hz: f64,
    target_median_hz: f64,
    k: f64,
    fast: bool,
) -> Vec<f32> {
    let map = PitchMap {
        speaker_median_hz,
        target_median_hz,
        k,
    };
    reshape(
        samples,
        sample_rate,
        map,
        if fast {
            Estimator::Dio
        } else {
            Estimator::Harvest
        },
    )
}
