//! Cylinders and set_depth/match_depth (from the gauss integral port).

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
fn cylinders_take_radius_height_and_depth() {
    let logs = run(r#"
        local c = m.Cylinder({ radius = 0.5, height = 3 })
        print(string.format('%.2f %.2f %.2f', c:get_width(), c:get_height(), c:get_depth()))
        c:set_depth(1, true)
        print(string.format('%.2f %.2f', c:get_width(), c:get_depth()))
        c:set_width(2)
        print(string.format('%.2f %.2f', c:get_width(), c:get_depth()))
        c:match_depth(m.Cylinder({ height = 4 }), true)
        print(string.format('%.2f %.2f', c:get_width(), c:get_depth()))
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "1.00 1.00 3.00");
    assert_eq!(logs[1], "1.00 1.00");
    // Uniform, as in manim: depth scales too.
    assert_eq!(logs[2], "2.00 2.00");
    assert_eq!(logs[3], "2.00 4.00");
}
