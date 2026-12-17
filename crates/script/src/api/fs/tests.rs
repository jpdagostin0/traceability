use crate::{Files, Runtime, ScriptError};

fn files(entries: &[(&str, &str)]) -> Files {
    let mut files = Files::new();
    for (path, data) in entries {
        files.insert(path, data.as_bytes()).unwrap();
    }
    files
}

fn load(entries: &[(&str, &str)], source: &str) -> Result<Runtime, ScriptError> {
    let mut runtime = Runtime::new();
    runtime.set_files(files(entries));
    runtime.load(source)?;
    Ok(runtime)
}

/// Loads `body` as the chunk of a script that draws a unit sphere and
/// returns the lines it printed.
fn logs(entries: &[(&str, &str)], body: &str) -> Vec<String> {
    let source = format!("{body}\nfunction pipeline.draw(pl) pl:sphere(0, 0, 0, 1) end");
    let mut runtime = load(entries, &source).unwrap_or_else(|e| panic!("{e}"));
    runtime.take_logs()
}

#[test]
fn files_are_reachable() {
    let lines = logs(
        &[("data/a.txt", "hello"), ("b.txt", "")],
        "print(pipeline.fs.read('data/a.txt'))
         print(pipeline.fs.exists('data/a.txt'), pipeline.fs.exists('nope'))
         print(#pipeline.fs.read('b.txt'))
         print(pcall(pipeline.fs.read, 'nope'))",
    );
    assert_eq!(lines[0], "hello");
    assert_eq!(lines[1], "true\tfalse");
    assert_eq!(lines[2], "0");
    assert!(
        lines[3].starts_with("false\t") && lines[3].contains("no file 'nope'"),
        "{lines:?}"
    );
}

#[test]
fn list_is_sorted_and_filtered() {
    let lines = logs(
        &[
            ("z.lua", ""),
            ("data/b.csv", ""),
            ("data/a.csv", ""),
            ("datum", ""),
        ],
        "print(table.concat(pipeline.fs.list(), ' '))
         print(table.concat(pipeline.fs.list('data'), ' '))
         print(#pipeline.fs.list('empty'))",
    );
    assert_eq!(
        lines,
        [
            "data/a.csv data/b.csv datum z.lua",
            "data/a.csv data/b.csv",
            "0"
        ]
    );
}

#[test]
fn paths_are_normalised() {
    let lines = logs(
        &[("./data/a.txt", "x")],
        "print(pipeline.fs.read('/data/a.txt'), pipeline.fs.read('./data/a.txt'))
         print(pipeline.fs.list()[1])
         print(pcall(pipeline.fs.list, '../x'))",
    );
    assert_eq!(lines[0], "x\tx");
    assert_eq!(lines[1], "data/a.txt");
    assert!(
        lines[2].starts_with("false\t") && lines[2].contains("'..'"),
        "{lines:?}"
    );
}

#[test]
fn require_caches_modules() {
    let lines = logs(
        &[("counter.lua", "print('loading', ...) return { n = 0 }")],
        "local a = require 'counter'
         a.n = a.n + 1
         local b = require 'counter'
         print(b.n, a == b)",
    );
    assert_eq!(lines, ["loading\tcounter", "1\ttrue"]);
}

#[test]
fn require_resolves_nested_modules() {
    let lines = logs(
        &[
            ("shapes/init.lua", "return { gear = require 'shapes.gear' }"),
            (
                "shapes/gear.lua",
                "local util = require 'util' return { teeth = util.double(6) }",
            ),
            (
                "util.lua",
                "return { double = function(x) return 2 * x end }",
            ),
            ("side.lua", "x = 1"),
        ],
        "print(require('shapes').gear.teeth)
         print(require('side'), x)",
    );
    assert_eq!(lines, ["12", "true\t1"]);
}

#[test]
fn missing_modules_are_reported() {
    let error = load(&[], "\nrequire 'shapes.gear'").err().unwrap();
    assert!(
        error.message.contains("module 'shapes.gear' not found"),
        "{error:?}"
    );
    assert!(error.message.contains("shapes/gear.lua"), "{error:?}");
    assert!(error.message.contains("shapes/gear/init.lua"), "{error:?}");
    assert_eq!(error.line, Some(2), "{error:?}");
}

#[test]
fn module_errors_name_the_module_file() {
    let error = load(
        &[("shapes/gear.lua", "local x = 1\n\nerror('bad gear')")],
        "require 'shapes.gear'",
    )
    .err()
    .unwrap();
    assert!(
        error.message.contains("shapes/gear.lua:3: bad gear"),
        "{error:?}"
    );

    let error = load(&[("broken.lua", "return {\n=")], "require 'broken'")
        .err()
        .unwrap();
    assert!(error.message.contains("broken.lua:2:"), "{error:?}");
}

#[test]
fn files_are_replaced_on_the_next_load() {
    let mut runtime = load(
        &[("a.lua", "return 1")],
        "require 'a' function pipeline.draw() end",
    )
    .unwrap();
    runtime.set_files(Files::new());
    let error = runtime
        .load("require 'a' function pipeline.draw() end")
        .err()
        .unwrap();
    assert!(error.message.contains("module 'a' not found"), "{error:?}");
}
