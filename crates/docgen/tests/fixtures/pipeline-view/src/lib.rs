//! Bevy WebGPU viewport stage of the pipeline.

/// Starts the view on the canvas matched by `canvas` (a CSS selector).
/// `on_event` receives every `ViewEvent` buffer as a `Uint8Array`.
pub fn run(canvas: &str, on_event: js_sys::Function) {
    let _ = (canvas, on_event);
}

/// Shows a frame: a `ScriptResponse` buffer whose body is a `Frame`.
pub fn frame(response: &[u8]) {
    let _ = response;
}
