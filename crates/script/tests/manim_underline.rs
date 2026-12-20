//! Underline (underline.lua).

use pipeline_script::Runtime;

/// Loads `body` (with `m` the manim module) and returns what it printed.
fn run(body: &str) -> Vec<String> {
    let mut runtime = Runtime::new();
    let source = format!("local m = require 'manim'\n{body}");
    runtime
        .load(&source)
        .unwrap_or_else(|e| panic!("{e}\n{source}"));
    runtime.take_logs()
}

#[test]
fn underline_spans_the_mobject() {
    let logs = run(r#"
        local sq = m.Square({ side_length = 2 })
        local u = m.Underline(sq)
        print(string.format('%.1f %.1f %.1f', u:get_start()[1], u:get_end()[1], u:get_start()[2]))
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "-1.0 1.0 -1.1");
}
