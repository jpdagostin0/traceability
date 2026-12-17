//! Generates the API reference from Doxygen comments in the Rust sources.

use std::process::ExitCode;

use clap::Parser;

fn main() -> ExitCode {
    pipeline_docgen::cli::run(pipeline_docgen::cli::Args::parse())
}
