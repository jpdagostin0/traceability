//! FlatBuffers messages shared by the script and view stages.
//!
//! The bindings under `generated/` come from `schema/*.fbs`; run
//! `scripts/proto.sh` after changing a schema.

#[allow(clippy::all, dead_code, unused_imports, non_snake_case, mismatched_lifetime_syntaxes)]
#[rustfmt::skip]
mod generated;

pub use flatbuffers;
pub use generated::pipeline::*;
