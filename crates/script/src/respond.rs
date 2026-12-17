//! Placeholder request handler: proves the Lua and FlatBuffers plumbing.

use pipeline_proto::flatbuffers::FlatBufferBuilder;
use pipeline_proto::flatbuffers::root;
use pipeline_proto::{
    ScriptError, ScriptErrorArgs, ScriptRequest, ScriptResponse, ScriptResponseArgs,
    ScriptResponseBody,
};

/// Answers a `ScriptRequest` buffer with a `ScriptResponse` buffer.
pub fn respond(request: &[u8]) -> Vec<u8> {
    let id = root::<ScriptRequest>(request).map(|r| r.id()).unwrap_or(0);
    let lua = mlua::Lua::new();
    let version: String = lua.load("return _VERSION").eval().unwrap_or_default();

    let mut builder = FlatBufferBuilder::new();
    let message = builder.create_string(&format!("{version}: runtime not implemented"));
    let error = ScriptError::create(&mut builder, &ScriptErrorArgs { message: Some(message), line: -1 });
    let response = ScriptResponse::create(
        &mut builder,
        &ScriptResponseArgs {
            id,
            logs: None,
            body_type: ScriptResponseBody::ScriptError,
            body: Some(error.as_union_value()),
        },
    );
    builder.finish(response, None);
    builder.finished_data().to_vec()
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn answers_with_an_error() {
        let bytes = respond(&[]);
        let response = root::<ScriptResponse>(&bytes).unwrap();
        let error = response.body_as_script_error().unwrap();
        assert!(error.message().starts_with("Lua 5.1"));
    }
}
