//! Generates the API reference from Doxygen comments in the Rust sources.
//!
//! The pipeline is: [`source`] finds and parses the files, [`parse`] collects
//! doc comments with `syn`, [`tags`] splits out the Doxygen tags, [`classify`]
//! builds the Lua and Rust references (using [`markdown`] for the text), and
//! [`meta`] writes the lua-language-server definitions from the same model.

use std::path::{Path, PathBuf};

pub mod classify;
pub mod cli;
pub mod diag;
pub mod lua_sig;
pub mod markdown;
pub mod meta;
pub mod model;
pub mod parse;
pub mod signature;
pub mod source;
pub mod tags;

/// Everything one run produces.
#[derive(Debug)]
pub struct Outputs {
    /// The reference both outputs are rendered from.
    pub docs: model::ApiDocs,
    /// Contents of `api.json`.
    pub json: String,
    /// Contents of `pipeline.lua`.
    pub lua: String,
    /// Errors and warnings, sorted by location.
    pub diagnostics: Vec<diag::Diagnostic>,
}

/// Reads the crates in `crate_dirs` and renders both outputs. Paths in the
/// output and in diagnostics are relative to `root`.
pub fn generate(root: &Path, crate_dirs: &[PathBuf]) -> Outputs {
    let mut diags = diag::Diagnostics::default();
    let crates: Vec<_> = crate_dirs
        .iter()
        .map(|dir| source::load_crate(root, dir, &mut diags))
        .collect();
    let docs = classify::build(&crates, &mut diags);
    let json = docs.to_json();
    let lua = meta::write(&docs);
    Outputs {
        docs,
        json,
        lua,
        diagnostics: diags.into_sorted(),
    }
}
