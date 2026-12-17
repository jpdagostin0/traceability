//! Lua 5.1 scripting stage of the pipeline.
//!
//! Turns a script and a time into a mesh, labels and measurements.

mod api;
pub mod runtime;
#[cfg(test)]
mod tests;

pub use runtime::Runtime;

/// Answers a `ScriptRequest` buffer with a `ScriptResponse` buffer.
///
/// @param request A finished `ScriptRequest`.
/// @return A finished `ScriptResponse`.
pub fn respond(request: &[u8]) -> Vec<u8> {
    Runtime::default().handle(request)
}
