//! The wasm-bindgen surface of the script stage.

use wasm_bindgen::prelude::*;

use crate::Responder;

/// Owns the Lua state of one script worker.
#[wasm_bindgen]
pub struct ScriptHost {
    responder: Responder,
}

#[wasm_bindgen]
impl ScriptHost {
    /// A host with no script loaded.
    #[wasm_bindgen(constructor)]
    pub fn new() -> ScriptHost {
        ScriptHost {
            responder: Responder::new(),
        }
    }

    /// Handles one `ScriptRequest` buffer and returns one `ScriptResponse` buffer.
    pub fn handle(&mut self, request: &[u8]) -> Vec<u8> {
        self.responder.handle(request)
    }
}

impl Default for ScriptHost {
    fn default() -> Self {
        Self::new()
    }
}
