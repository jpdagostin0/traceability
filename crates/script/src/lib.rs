//! Lua 5.1 scripting stage of the pipeline.
//!
//! A script is a Lua chunk that fills in callbacks on the global `pipeline`
//! table. [`Runtime`] loads it into a sandboxed Lua state and evaluates it
//! at any time on its timeline into a [`Frame`]: a tessellated mesh, labels
//! pinned in UV space, the measured volume and area, and track values.
//! [`Responder`] wraps the runtime in the FlatBuffers protocol of
//! `schema/script.fbs`; in the browser it is exposed as `ScriptHost`.

#[cfg(target_arch = "wasm32")]
mod allocator;
pub mod annotate;
mod api;
pub mod camera_path;
pub mod config;
pub mod drawing;
mod error;
pub mod files;
pub mod frame;
#[cfg(target_arch = "wasm32")]
mod host;
mod logs;
pub mod measure;
pub mod mesh;
pub mod obj;
mod respond;
mod runtime;
pub mod shapes;
pub mod timeline;

pub use config::Config;
pub use error::ScriptError;
pub use files::Files;
pub use frame::{Callout, Frame, Label, Shape, Stroke};
pub use respond::Responder;
pub use runtime::{MAX_SAMPLES, ObjFile, Runtime, ScriptInfo, TimelineSamples};
