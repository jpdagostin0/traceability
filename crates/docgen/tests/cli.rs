//! Runs the `pipeline-docgen` binary on small generated crates.

use std::fs;
use std::path::{Path, PathBuf};
use std::process::{Command, Output};

/// A scratch repository with one crate, removed on drop.
struct Repo(PathBuf);

impl Repo {
    fn new(name: &str, lib: &str) -> Repo {
        let dir =
            std::env::temp_dir().join(format!("pipeline-docgen-cli-{}-{name}", std::process::id()));
        let _ = fs::remove_dir_all(&dir);
        fs::create_dir_all(dir.join("demo/src")).unwrap();
        fs::write(
            dir.join("demo/Cargo.toml"),
            "[package]\nname = \"pipeline-demo\"\n",
        )
        .unwrap();
        fs::write(dir.join("demo/src/lib.rs"), lib).unwrap();
        Repo(dir)
    }

    fn path(&self) -> &Path {
        &self.0
    }

    fn run(&self, extra: &[&str]) -> Output {
        Command::new(env!("CARGO_BIN_EXE_pipeline-docgen"))
            .arg("--root")
            .arg(self.path())
            .args([
                "--crate",
                "demo",
                "--json",
                "out/api.json",
                "--lua",
                "out/pipeline.lua",
            ])
            .args(extra)
            .output()
            .unwrap()
    }
}

impl Drop for Repo {
    fn drop(&mut self) {
        let _ = fs::remove_dir_all(&self.0);
    }
}

fn stderr(output: &Output) -> String {
    String::from_utf8_lossy(&output.stderr).into_owned()
}

const GOOD: &str = "//! Demo crate.\n\n/// @brief Pushes.\n/// @lua pass:push()\nfn push() {}\n";

#[test]
fn writes_then_checks() {
    let repo = Repo::new("good", GOOD);
    let first = repo.run(&[]);
    assert!(first.status.success(), "{}", stderr(&first));
    assert!(stderr(&first).contains("wrote out/api.json"));
    let lua = fs::read_to_string(repo.path().join("out/pipeline.lua")).unwrap();
    assert!(lua.contains("function Pass:push() end"));

    let check = repo.run(&["--check"]);
    assert!(check.status.success(), "{}", stderr(&check));

    fs::write(repo.path().join("out/api.json"), "{}\n").unwrap();
    let stale = repo.run(&["--check"]);
    assert!(!stale.status.success());
    assert!(stderr(&stale).contains("out/api.json is out of date"));
    assert_eq!(
        fs::read_to_string(repo.path().join("out/api.json")).unwrap(),
        "{}\n"
    );
}

#[test]
fn malformed_tags_fail_with_locations() {
    let lib = "/// @brief A.\n/// @lua pass:surface(fn, opts\nfn a() {}\n\n/// @brief B.\n/// @code{.lua}\n/// x()\nfn b() {}\n";
    let repo = Repo::new("bad", lib);
    let out = repo.run(&[]);
    assert!(!out.status.success());
    let text = stderr(&out);
    assert!(
        text.contains("demo/src/lib.rs:2: error: missing `)` in `pass:surface(fn, opts`"),
        "{text}"
    );
    assert!(
        text.contains("demo/src/lib.rs:6: error: @code without a matching @endcode"),
        "{text}"
    );
    assert!(!repo.path().join("out/api.json").exists());
}

#[test]
fn warnings_pass_unless_strict() {
    let lib = "/// @lua pass:move(x)\nfn a() {}\n";
    let repo = Repo::new("warn", lib);
    let out = repo.run(&[]);
    assert!(out.status.success());
    let text = stderr(&out);
    assert!(
        text.contains("demo/src/lib.rs:2: warning: `pass:move` has no brief"),
        "{text}"
    );
    assert!(
        text.contains("demo/src/lib.rs:2: warning: `pass:move`: parameter `x` has no type"),
        "{text}"
    );
    let strict = repo.run(&["--strict", "--check"]);
    assert!(!strict.status.success());
}

#[test]
fn unparsable_files_are_reported() {
    let repo = Repo::new("syntax", "fn a( {}\n");
    let out = repo.run(&[]);
    assert!(!out.status.success());
    assert!(
        stderr(&out).contains("demo/src/lib.rs:1: error: cannot parse"),
        "{}",
        stderr(&out)
    );
}
