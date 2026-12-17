//! The wasm-bindgen surface of the script stage.

use wasm_bindgen::prelude::*;

/// Owns the Lua state of one script worker.
#[wasm_bindgen]
pub struct ScriptHost {}

#[wasm_bindgen]
impl ScriptHost {
    #[wasm_bindgen(constructor)]
    pub fn new() -> ScriptHost {
        ScriptHost {}
    }

    /// Handles one `ScriptRequest` buffer and returns one `ScriptResponse` buffer.
    pub fn handle(&mut self, request: &[u8]) -> Vec<u8> {
        crate::respond(request)
    }
}

impl Default for ScriptHost {
    fn default() -> Self {
        Self::new()
    }
}
