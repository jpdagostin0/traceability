//! Bevy WebGPU viewport stage of the pipeline.

use wasm_bindgen::prelude::*;

/// Starts the view on the canvas matched by `canvas` (a CSS selector).
/// `on_event` receives every `ViewEvent` buffer as a `Uint8Array`.
#[wasm_bindgen]
pub fn run(canvas: &str, on_event: js_sys::Function) {
    let _ = (canvas, on_event);
}

/// Shows a frame: a `ScriptResponse` buffer whose body is a `Frame`.
#[wasm_bindgen]
pub fn frame(response: &[u8]) {
    let _ = response;
}

/// Applies one `ViewCommand` buffer.
#[wasm_bindgen]
pub fn command(command: &[u8]) {
    let _ = command;
}
