//! Reshaping a synthetic voiced signal lands its F0 where the mapping says.

use pipeline_voice::{Estimator, PitchMap, reshape, world};

const FS: u32 = 22050;

/// One second of a 200 Hz glottal-like buzz: harmonics falling off as 1/n.
fn buzz(f0: f64) -> Vec<f32> {
    (0..FS)
        .map(|i| {
            let t = f64::from(i) / f64::from(FS);
            let mut s = 0.0;
            let mut n = 1.0;
            while n * f0 < 5000.0 {
                s += (std::f64::consts::TAU * n * f0 * t).sin() / n;
                n += 1.0;
            }
            (0.3 * s) as f32
        })
        .collect()
}

/// Median Harvest F0 of the voiced frames.
fn median_f0(samples: &[f32]) -> f64 {
    let x: Vec<f64> = samples.iter().map(|&s| f64::from(s)).collect();
    let mut voiced: Vec<f64> = world::f0(&x, FS as i32, Estimator::Harvest)
        .f0
        .into_iter()
        .filter(|&f| f > 0.0)
        .collect();
    assert!(voiced.len() > 100, "{} voiced frames", voiced.len());
    voiced.sort_by(f64::total_cmp);
    voiced[voiced.len() / 2]
}

fn check(map: PitchMap, estimator: Estimator, expected: f64) {
    let input = buzz(200.0);
    let output = reshape(&input, FS, map, estimator);
    assert_eq!(output.len(), input.len());
    assert!(output.iter().all(|s| s.is_finite() && s.abs() <= 1.0));
    let f0 = median_f0(&output);
    assert!(
        (f0 / expected - 1.0).abs() < 0.02,
        "{estimator:?}: F0 {f0:.1} Hz, expected {expected:.1} Hz"
    );
}

#[test]
fn input_is_voiced_at_200_hz() {
    let f0 = median_f0(&buzz(200.0));
    assert!((f0 - 200.0).abs() < 2.0, "{f0}");
}

#[test]
fn shift_moves_the_median() {
    let map = PitchMap {
        speaker_median_hz: 200.0,
        target_median_hz: 150.0,
        k: 1.344,
    };
    check(map, Estimator::Harvest, 150.0);
    check(map, Estimator::Dio, 150.0);
}

#[test]
fn k_scales_the_distance_from_the_median() {
    // 200 Hz is 7.02 semitones above 133.3 Hz; k = 1.344 makes it 9.44 above 127.9 Hz.
    let map = PitchMap {
        speaker_median_hz: 133.3,
        target_median_hz: 127.9,
        k: 1.344,
    };
    let expected = 127.9 * (200.0f64 / 133.3).powf(1.344);
    check(map, Estimator::Harvest, expected);
}

#[test]
fn identity_keeps_pitch_and_short_input_passes_through() {
    let map = PitchMap {
        speaker_median_hz: 132.2,
        target_median_hz: 132.2,
        k: 1.0,
    };
    check(map, Estimator::Harvest, 200.0);
    let short = vec![0.25f32; 100];
    assert_eq!(reshape(&short, FS, map, Estimator::Harvest), short);
}
