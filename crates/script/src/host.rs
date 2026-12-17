//! The wasm-bindgen surface of the script stage.

use wasm_bindgen::prelude::*;

use crate::Responder;
use crate::drawing::text;

#[wasm_bindgen]
extern "C" {
    /// `toPaths` of `web/src/engine/tex.ts`, which the worker puts on its
    /// global scope as `pipelineTex` before handling requests.
    #[wasm_bindgen(catch, js_namespace = pipelineTex, js_name = toPaths)]
    fn tex_to_paths(tex: &str) -> Result<Option<String>, JsValue>;
}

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
        text::set_renderer(Some(Box::new(|tex| tex_to_paths(tex).ok().flatten())));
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
