//! Owns the Lua state and evaluates frames.

use std::collections::BTreeMap;

/// Maximum number of keyframes in one track.
pub const MAX_KEYFRAMES: usize = 4096;

/// A loaded script.
///
/// Frames are evaluated in any order, so nothing here depends on how many
/// times [`Runtime::evaluate`] ran. See [the frame type](crate::Frame).
///
/// # Examples
///
/// ```no_run
/// # use pipeline_script::Runtime;
/// let mut runtime = Runtime::default();
/// let frame = runtime.evaluate(0.5);
/// ```
#[derive(Default)]
pub struct Runtime {
    /// Length of the timeline in seconds.
    pub duration: f64,
    tracks: BTreeMap<String, Vec<(f64, f64)>>,
}

/// Errors raised while running a script.
#[derive(Debug)]
pub enum ScriptError {
    /// The chunk did not compile.
    Syntax { line: u32, message: String },
    /// A callback raised an error.
    Runtime(String),
}

/// Result of a script call.
pub type Result<T> = std::result::Result<T, ScriptError>;

/// Something that can be measured.
pub trait Measure {
    /// Enclosed volume, meaningful for closed surfaces.
    fn volume(&self) -> f64;

    /// Total surface area.
    fn area(&self) -> f64 {
        0.0
    }
}

impl Runtime {
    /// Evaluates the scene at `time`.
    ///
    /// Runs `pipeline.update(time)` and then `pipeline.draw(pass)`.
    ///
    /// @param time Seconds from the start of the timeline.
    /// @returns The encoded `Frame`, or the script's error.
    pub fn evaluate(&mut self, time: f64) -> Result<Vec<u8>> {
        let _ = time;
        Ok(Vec::new())
    }

    /// Handles one request buffer.
    pub fn handle(&mut self, request: &[u8]) -> Vec<u8> {
        request.to_vec()
    }

    /// Not part of the public API.
    fn reset(&mut self) {
        self.tracks.clear();
    }
}

impl Measure for Runtime {
    /// Trait impl docs are not repeated.
    fn volume(&self) -> f64 {
        0.0
    }
}

/// Private helpers are skipped.
fn helper() {}
