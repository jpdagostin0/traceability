//! Command line: generate or check the committed outputs.

use std::fs;
use std::path::{Path, PathBuf};
use std::process::ExitCode;

use clap::Parser;

use crate::diag::Level;

/// Generates web/src/generated/api.json and lua/library/pipeline.lua from
/// the Doxygen comments in the Rust sources.
#[derive(Debug, Parser)]
#[command(name = "pipeline-docgen", version)]
pub struct Args {
    /// Repository root; other paths are relative to it.
    #[arg(long, value_name = "DIR", default_value_os_t = default_root())]
    pub root: PathBuf,

    /// Crate directory to document (repeatable). Its `src/` is read, or the
    /// directory itself when there is no `src/`.
    #[arg(long = "crate", value_name = "DIR", default_values = ["crates/script", "crates/view"])]
    pub crates: Vec<PathBuf>,

    /// Where to write the API reference JSON.
    #[arg(
        long,
        value_name = "PATH",
        default_value = "web/src/generated/api.json"
    )]
    pub json: PathBuf,

    /// Where to write the lua-language-server definitions.
    #[arg(long, value_name = "PATH", default_value = "lua/library/pipeline.lua")]
    pub lua: PathBuf,

    /// Write nothing; fail if the outputs differ from what would be written.
    #[arg(long)]
    pub check: bool,

    /// Treat warnings as errors.
    #[arg(long)]
    pub strict: bool,
}

/// The workspace root, two levels above this crate's manifest.
fn default_root() -> PathBuf {
    Path::new(env!("CARGO_MANIFEST_DIR"))
        .join("../..")
        .canonicalize()
        .unwrap_or_else(|_| PathBuf::from("."))
}

/// Runs the tool and returns the process exit code.
pub fn run(args: Args) -> ExitCode {
    let root = &args.root;
    let crates: Vec<PathBuf> = args.crates.iter().map(|c| root.join(c)).collect();
    let outputs = crate::generate(root, &crates);
    let mut failed = false;
    for d in &outputs.diagnostics {
        eprintln!("{d}");
        failed |= d.level == Level::Error || args.strict;
    }
    if failed {
        eprintln!("pipeline-docgen: stopped because of the errors above");
        return ExitCode::FAILURE;
    }

    let files = [
        (root.join(&args.json), outputs.json),
        (root.join(&args.lua), outputs.lua),
    ];
    let mut stale = false;
    for (path, content) in &files {
        let current = fs::read_to_string(path).ok();
        let shown = path.strip_prefix(root).unwrap_or(path).display();
        if current.as_deref() == Some(content.as_str()) {
            continue;
        }
        if args.check {
            eprintln!("{shown} is out of date; run scripts/docs.sh");
            stale = true;
            continue;
        }
        let written = path
            .parent()
            .map_or(Ok(()), fs::create_dir_all)
            .and_then(|()| fs::write(path, content));
        if let Err(err) = written {
            eprintln!("cannot write {shown}: {err}");
            return ExitCode::FAILURE;
        }
        eprintln!("wrote {shown}");
    }
    if stale {
        ExitCode::FAILURE
    } else {
        ExitCode::SUCCESS
    }
}
