//! Checks the generated definitions with the real lua-language-server.
//!
//! The server is found through `LUA_LANGUAGE_SERVER`, the repository's
//! `.tools/` (see `scripts/fetch-tools.sh`) or `PATH`. Without one the test
//! prints a note and passes.

use std::collections::BTreeSet;
use std::fs;
use std::path::{Path, PathBuf};
use std::process::Command;

use pipeline_docgen::generate;

fn manifest_dir() -> PathBuf {
    PathBuf::from(env!("CARGO_MANIFEST_DIR"))
}

fn find_server() -> Option<PathBuf> {
    if let Some(path) = std::env::var_os("LUA_LANGUAGE_SERVER") {
        return Some(PathBuf::from(path));
    }
    let tools = manifest_dir().join("../../.tools/lua-language-server/bin/lua-language-server");
    if tools.is_file() {
        return Some(tools);
    }
    std::env::split_paths(&std::env::var_os("PATH")?)
        .map(|dir| dir.join("lua-language-server"))
        .find(|p| p.is_file())
}

/// Runs `--check` on a workspace holding the fixture definitions and
/// `script`, and returns `(line, code)` for each diagnostic in the script.
fn check(server: &Path, name: &str, script: &str) -> BTreeSet<(u32, String)> {
    let fixtures = manifest_dir().join("tests/fixtures");
    let out = generate(
        &manifest_dir(),
        &[
            fixtures.join("pipeline-script"),
            fixtures.join("pipeline-view"),
        ],
    );

    let dir =
        std::env::temp_dir().join(format!("pipeline-docgen-lls-{}-{name}", std::process::id()));
    let _ = fs::remove_dir_all(&dir);
    let ws = dir.join("ws");
    fs::create_dir_all(ws.join("library")).unwrap();
    fs::write(ws.join("library/pipeline.lua"), &out.lua).unwrap();
    fs::write(
        ws.join(".luarc.json"),
        r#"{ "runtime.version": "Lua 5.1", "workspace.library": ["library"] }"#,
    )
    .unwrap();
    fs::copy(fixtures.join("lua").join(script), ws.join(script)).unwrap();

    let report = dir.join("check.json");
    let status = Command::new(server)
        .arg(format!("--check={}", ws.display()))
        .arg("--checklevel=Information")
        .arg("--check_format=json")
        .arg(format!("--check_out_path={}", report.display()))
        .arg(format!("--logpath={}", dir.join("log").display()))
        .output()
        .expect("lua-language-server runs");
    let text = fs::read_to_string(&report).unwrap_or_else(|_| {
        panic!(
            "no report from lua-language-server: {}",
            String::from_utf8_lossy(&status.stdout)
        )
    });
    let report: serde_json::Value = serde_json::from_str(&text).unwrap_or(serde_json::Value::Null);

    let mut found = BTreeSet::new();
    for (uri, diagnostics) in report.as_object().into_iter().flatten() {
        let file = if uri.ends_with(script) {
            script
        } else {
            "library"
        };
        for d in diagnostics.as_array().into_iter().flatten() {
            let line = d["range"]["start"]["line"].as_u64().unwrap_or(0) as u32 + 1;
            let code = d["code"].as_str().unwrap_or("").to_owned();
            eprintln!(
                "{file}:{line}: {code}: {}",
                d["message"].as_str().unwrap_or("")
            );
            found.insert((
                line,
                if file == script {
                    code
                } else {
                    format!("library:{code}")
                },
            ));
        }
    }
    let _ = fs::remove_dir_all(&dir);
    found
}

#[test]
fn definitions_type_a_script_using_the_whole_api() {
    let Some(server) = find_server() else {
        eprintln!("lua-language-server not found; set LUA_LANGUAGE_SERVER to run this test");
        return;
    };
    let found = check(&server, "clean", "sample.lua");
    assert!(found.is_empty(), "unexpected diagnostics: {found:?}");
}

#[test]
fn definitions_catch_misuse() {
    let Some(server) = find_server() else {
        eprintln!("lua-language-server not found; set LUA_LANGUAGE_SERVER to run this test");
        return;
    };
    let found = check(&server, "negative", "negative.lua");
    let expected: BTreeSet<(u32, String)> = [
        (4, "undefined-field"),
        (6, "assign-type-mismatch"),
        (7, "undefined-field"),
        (12, "inject-field"),
    ]
    .into_iter()
    .map(|(line, code)| (line, code.to_owned()))
    .collect();
    assert_eq!(found, expected);
}
