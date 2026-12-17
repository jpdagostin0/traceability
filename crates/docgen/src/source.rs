//! Finds and parses the Rust sources of the documented crates.

use std::collections::BTreeSet;
use std::fs;
use std::path::{Path, PathBuf};

use serde::Deserialize;
use walkdir::WalkDir;

use crate::diag::Diagnostics;
use crate::parse::{self, DocBlock};

/// The doc comments of one crate.
#[derive(Debug, Clone)]
pub struct CrateDocs {
    /// Package name from `Cargo.toml`, or the directory name.
    pub name: String,
    /// Blocks in file order (paths sorted), then source order.
    pub blocks: Vec<DocBlock>,
}

#[derive(Deserialize)]
struct Manifest {
    package: Option<Package>,
}

#[derive(Deserialize)]
struct Package {
    name: String,
}

/// `root`-relative path with `/` separators, for messages and `source.file`.
pub fn relative(root: &Path, path: &Path) -> String {
    let rel = path.strip_prefix(root).unwrap_or(path);
    rel.components()
        .map(|c| c.as_os_str().to_string_lossy())
        .collect::<Vec<_>>()
        .join("/")
}

fn package_name(dir: &Path) -> Option<String> {
    let text = fs::read_to_string(dir.join("Cargo.toml")).ok()?;
    let manifest: Manifest = toml::from_str(&text).ok()?;
    manifest.package.map(|p| p.name)
}

/// Reads every `.rs` file under `dir/src` (or `dir` itself when it has no
/// `src`), skipping files that only exist for `#[cfg(test)]`.
pub fn load_crate(root: &Path, dir: &Path, diags: &mut Diagnostics) -> CrateDocs {
    let name = package_name(dir).unwrap_or_else(|| {
        dir.file_name()
            .map(|n| n.to_string_lossy().into_owned())
            .unwrap_or_default()
    });
    let src = if dir.join("src").is_dir() {
        dir.join("src")
    } else {
        dir.to_owned()
    };
    if !src.is_dir() {
        diags.error(&relative(root, dir), 0, "no such crate directory");
        return CrateDocs {
            name,
            blocks: Vec::new(),
        };
    }

    let mut files = Vec::new();
    for entry in WalkDir::new(&src).sort_by_file_name() {
        let entry = match entry {
            Ok(entry) => entry,
            Err(err) => {
                diags.error(&relative(root, &src), 0, err.to_string());
                continue;
            }
        };
        let path = entry.path();
        if !entry.file_type().is_file() || path.extension().is_none_or(|e| e != "rs") {
            continue;
        }
        let rel = relative(root, path);
        let text = match fs::read_to_string(path) {
            Ok(text) => text,
            Err(err) => {
                diags.error(&rel, 0, format!("cannot read: {err}"));
                continue;
            }
        };
        match syn::parse_file(&text) {
            Ok(ast) => files.push((path.to_owned(), rel, ast)),
            Err(err) => {
                let line = err.span().start().line as u32;
                diags.error(&rel, line, format!("cannot parse: {err}"));
            }
        }
    }

    let excluded = test_only_paths(&files);
    let root_file = ["lib.rs", "main.rs"]
        .into_iter()
        .map(|f| src.join(f))
        .find(|p| p.is_file());
    let mut blocks = Vec::new();
    for (path, rel, ast) in &files {
        if excluded.iter().any(|ex| path.starts_with(ex)) {
            continue;
        }
        let crate_root = root_file.as_deref() == Some(path.as_path());
        blocks.extend(parse::ast_docs(rel, ast, crate_root));
    }
    CrateDocs { name, blocks }
}

/// Files and directories of modules declared `#[cfg(test)] mod name;`.
fn test_only_paths(files: &[(PathBuf, String, syn::File)]) -> BTreeSet<PathBuf> {
    let mut paths = BTreeSet::new();
    for (path, _, ast) in files {
        let Some(parent) = path.parent() else {
            continue;
        };
        let stem = path
            .file_stem()
            .map(|s| s.to_string_lossy().into_owned())
            .unwrap_or_default();
        // `foo.rs` declares its children in `foo/`; `lib.rs`, `main.rs` and
        // `mod.rs` declare them next to themselves.
        let base = if ["lib", "main", "mod"].contains(&stem.as_str()) {
            parent.to_owned()
        } else {
            parent.join(&stem)
        };
        for name in parse::test_modules(ast) {
            paths.insert(base.join(format!("{name}.rs")));
            paths.insert(base.join(&name));
        }
    }
    paths
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn relative_paths_use_slashes() {
        let root = Path::new("/repo");
        assert_eq!(
            relative(root, Path::new("/repo/crates/a/src/lib.rs")),
            "crates/a/src/lib.rs"
        );
    }
}
