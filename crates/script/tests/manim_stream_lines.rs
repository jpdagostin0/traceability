//! StreamLines and AnimatedStreamLines.

use pipeline_script::Runtime;

fn run(body: &str) -> Vec<String> {
    let mut runtime = Runtime::new();
    let source = format!("local m = require 'manim'\n{body}");
    runtime
        .load(&source)
        .unwrap_or_else(|e| panic!("{e}\n{source}"));
    runtime.take_logs()
}

#[test]
fn stream_lines_follow_the_field() {
    let logs = run(r#"
        -- A rotation field: every line stays on its circle.
        local lines = m.StreamLines(function(p) return m.vec(-p[2], p[1], 0) end,
          { x_min = -2, x_max = 2, y_min = -2, y_max = 2, delta_x = 1, delta_y = 1, virtual_time = 1 })
        local ok = true
        for _, line in ipairs(lines.submobjects) do
          local a, b = line.line_points[1], line.line_points[#line.line_points]
          local ra, rb = math.sqrt(a[1]^2 + a[2]^2), math.sqrt(b[1]^2 + b[2]^2)
          if math.abs(ra - rb) > 1e-3 then ok = false end
        end
        print(lines:len() > 10, ok)
        local scene = m.Scene()
        scene:add(m.AnimatedStreamLines(lines, 0))
        scene:wait(2)
        scene:install()
    "#);
    assert_eq!(logs[0], "true\ttrue");
}
