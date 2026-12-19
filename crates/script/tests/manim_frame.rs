//! manim's frame rectangles: ScreenRectangle and FullScreenRectangle.

use pipeline_script::Runtime;

/// Loads `body` (with `m` the manim module) and returns what it printed.
fn run(body: &str) -> (Runtime, Vec<String>) {
    let mut runtime = Runtime::new();
    let source = format!("local m = require 'manim'\n{body}");
    runtime
        .load(&source)
        .unwrap_or_else(|e| panic!("{e}\n{source}"));
    let logs = runtime.take_logs();
    (runtime, logs)
}

#[test]
fn screen_rectangles_are_sixteen_by_nine() {
    let (_, logs) = run(r#"
        local r = m.ScreenRectangle({ height = 4 })
        print(string.format('%.4f %.4f', r:get_width(), r:get_height()))
        local full = m.FullScreenRectangle()
        print(string.format('%.3f %.3f', full:get_width() - m.FRAME_WIDTH, full:get_height() - m.FRAME_HEIGHT))
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "7.1111 4.0000");
    assert_eq!(logs[1], "0.000 0.000");
}
