//! StreamLines and AnimatedStreamLines (manimlib's mobject/vector_field.py):
//! integral curves from a jittered grid, flashes running along them.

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
fn lines_follow_the_field_and_stop_at_arc_length() {
    let logs = run(r#"
        local rot = function(p) return m.vec(-p[2], p[1], 0) end
        local lines = m.StreamLines(rot, { x_range = { 1, 2, 1 }, y_range = { 0, 0, 1 }, step_multiple = 1,
          noise_factor = 0, arc_len = 1, color_by_magnitude = false })
        print(lines:len())
        local l = lines[1]
        local pts = l:get_all_points()
        local s, e = pts[1], pts[#pts]
        -- a circle of radius 1 around the origin, about one unit of arc
        print(string.format('%.2f %.2f %.1f', m.norm(s), m.norm(e), l.duration))
        local again = m.StreamLines(rot, { x_range = { -1, 1, 1 }, y_range = { -1, 1, 1 }, seed = 3 })
        local same = m.StreamLines(rot, { x_range = { -1, 1, 1 }, y_range = { -1, 1, 1 }, seed = 3 })
        print(again[2]:get_all_points()[1][1] == same[2]:get_all_points()[1][1])
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "2");
    assert_eq!(logs[1], "1.00 1.03 1.0");
    assert_eq!(logs[2], "true");
}

#[test]
fn animated_lines_show_a_window_after_their_lag() {
    let logs = run(r#"
        local scene = m.Scene()
        local lines = m.StreamLines(function(p) return m.vec(1, 0, 0) end,
          { x_range = { 0, 0, 1 }, y_range = { 0, 0, 1 }, noise_factor = 0, arc_len = 2 })
        local anim = m.AnimatedStreamLines(lines, { lag_range = 0, time_width = 0.5 })
        scene:add(anim)
        scene:wait(3)
        local function span(t)
          return scene:evaluate(t, function()
            local lo, hi = anim:get_bounds()
            return string.format('%.2f %.2f', lo[1], hi[1])
          end)
        end
        print(span(0.5))
        print(span(1.0))
        scene:install()
    "#);
    // a 2 s line 2 units long: at 1 s the window is [0.25, 0.75] of it
    assert_eq!(logs[0], "0.00 0.75");
    assert_eq!(logs[1], "0.50 1.50");
}
