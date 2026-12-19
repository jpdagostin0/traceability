//! Safe calls into the WORLD vocoder (M. Morise, modified BSD), compiled from
//! C++ by `rsworld-sys`.

use rsworld_sys::{
    CheapTrick, CheapTrickOption, D4C, D4COption, Dio, DioOption, GetSamplesForDIO,
    GetSamplesForHarvest, Harvest, HarvestOption, InitializeCheapTrickOption, InitializeD4COption,
    InitializeDioOption, StoneMask, Synthesis,
};

/// The frame period of every analysis, in milliseconds (WORLD's default).
pub const FRAME_PERIOD: f64 = 5.0;

/// The F0 search range in Hz: the range the speaker constants were measured with.
pub const F0_FLOOR: f64 = 60.0;
pub const F0_CEIL: f64 = 400.0;

/// How to estimate F0.
#[derive(Clone, Copy, Debug, PartialEq, Eq)]
pub enum Estimator {
    /// Harvest: robust, the estimator the constants were measured with.
    Harvest,
    /// Dio refined by StoneMask: faster, more voiced/unvoiced errors.
    Dio,
}

/// F0 per frame (0 when unvoiced) and each frame's time in seconds.
pub struct Contour {
    pub f0: Vec<f64>,
    pub times: Vec<f64>,
}

fn len(x: &[f64]) -> i32 {
    i32::try_from(x.len()).expect("signal too long")
}

/// Estimates the F0 contour of `x` sampled at `fs` Hz.
pub fn f0(x: &[f64], fs: i32, estimator: Estimator) -> Contour {
    match estimator {
        Estimator::Harvest => {
            let option = HarvestOption {
                f0_floor: F0_FLOOR,
                f0_ceil: F0_CEIL,
                frame_period: FRAME_PERIOD,
            };
            let frames = unsafe { GetSamplesForHarvest(fs, len(x), FRAME_PERIOD) } as usize;
            let (mut f0, mut times) = (vec![0.0; frames], vec![0.0; frames]);
            unsafe {
                Harvest(
                    x.as_ptr(),
                    len(x),
                    fs,
                    &option,
                    times.as_mut_ptr(),
                    f0.as_mut_ptr(),
                )
            };
            Contour { f0, times }
        }
        Estimator::Dio => {
            let mut option = DioOption {
                f0_floor: 0.0,
                f0_ceil: 0.0,
                channels_in_octave: 0.0,
                frame_period: 0.0,
                speed: 0,
                allowed_range: 0.0,
            };
            unsafe { InitializeDioOption(&mut option) };
            option.f0_floor = F0_FLOOR;
            option.f0_ceil = F0_CEIL;
            option.frame_period = FRAME_PERIOD;
            let frames = unsafe { GetSamplesForDIO(fs, len(x), FRAME_PERIOD) } as usize;
            let (mut raw, mut times) = (vec![0.0; frames], vec![0.0; frames]);
            unsafe {
                Dio(
                    x.as_ptr(),
                    len(x),
                    fs,
                    &option,
                    times.as_mut_ptr(),
                    raw.as_mut_ptr(),
                )
            };
            let mut f0 = vec![0.0; frames];
            unsafe {
                StoneMask(
                    x.as_ptr(),
                    len(x),
                    fs,
                    times.as_ptr(),
                    raw.as_ptr(),
                    len(&raw),
                    f0.as_mut_ptr(),
                )
            };
            Contour { f0, times }
        }
    }
}

/// One row of `bins` values per frame, with the row pointers WORLD reads and writes.
pub struct Matrix {
    rows: Vec<Vec<f64>>,
}

impl Matrix {
    fn new(frames: usize, bins: usize) -> Self {
        Self {
            rows: vec![vec![0.0; bins]; frames],
        }
    }

    fn pointers_mut(&mut self) -> Vec<*mut f64> {
        self.rows.iter_mut().map(|row| row.as_mut_ptr()).collect()
    }

    fn pointers(&self) -> Vec<*const f64> {
        self.rows.iter().map(|row| row.as_ptr()).collect()
    }
}

/// The spectral envelope (CheapTrick) and aperiodicity (D4C) of `x`, and their FFT size.
pub fn analyse(x: &[f64], fs: i32, contour: &Contour) -> (Matrix, Matrix, i32) {
    // CheapTrick's defaults (f0_floor 71 Hz and the FFT size for it), as pyworld uses them.
    // (rsworld-sys declares GetFFTSizeForCheapTrick without its int result: don't call it.)
    let mut option = CheapTrickOption {
        q1: 0.0,
        f0_floor: 0.0,
        fft_size: 0,
    };
    unsafe { InitializeCheapTrickOption(fs, &mut option) };
    let bins = option.fft_size as usize / 2 + 1;
    let frames = contour.f0.len();
    let (f0, times) = (&contour.f0, &contour.times);
    let mut envelope = Matrix::new(frames, bins);
    let mut rows = envelope.pointers_mut();
    unsafe {
        CheapTrick(
            x.as_ptr(),
            len(x),
            fs,
            times.as_ptr(),
            f0.as_ptr(),
            len(f0),
            &option,
            rows.as_mut_ptr(),
        );
    }
    let mut d4c = D4COption { threshold: 0.0 };
    unsafe { InitializeD4COption(&mut d4c) };
    let mut aperiodicity = Matrix::new(frames, bins);
    let mut rows = aperiodicity.pointers_mut();
    unsafe {
        D4C(
            x.as_ptr(),
            len(x),
            fs,
            times.as_ptr(),
            f0.as_ptr(),
            len(f0),
            option.fft_size,
            &d4c,
            rows.as_mut_ptr(),
        );
    }
    (envelope, aperiodicity, option.fft_size)
}

/// Resynthesises `samples` samples from an F0 contour, envelope and aperiodicity.
pub fn synthesise(
    f0: &[f64],
    envelope: &Matrix,
    aperiodicity: &Matrix,
    fft_size: i32,
    fs: i32,
    samples: usize,
) -> Vec<f64> {
    let mut y = vec![0.0; samples];
    let (sp, ap) = (envelope.pointers(), aperiodicity.pointers());
    let samples = i32::try_from(samples).expect("signal too long");
    unsafe {
        Synthesis(
            f0.as_ptr(),
            len(f0),
            sp.as_ptr(),
            ap.as_ptr(),
            fft_size,
            FRAME_PERIOD,
            fs,
            samples,
            y.as_mut_ptr(),
        );
    }
    y
}
