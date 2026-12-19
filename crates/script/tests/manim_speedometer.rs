//! The speedometer, the counter and the GraphScene line helpers used by the
//! car scenes of Essence of Calculus.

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
fn speedometer_needle_points_at_velocities() {
    let logs = run(r#"
        local s = m.Speedometer()
        local function deg() return string.format('%.1f', math.deg(s:get_needle_angle())) end
        print(deg())
        s:move_needle_to_velocity(70)
        print(deg())
        s:move_needle_to_velocity(35)
        print(deg())
        s:scale(2, { about_point = m.ORIGIN }):shift(m.RIGHT * 3)
        local p = s:get_pivot()
        print(string.format('%.2f %.2f', p[1], p[2]), deg())
        local tip = s:get_needle_tip()
        print(string.format('%.2f', tip[2] - p[2]))
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "-150.0");
    assert_eq!(logs[1], "-30.0");
    assert_eq!(logs[2], "90.0");
    assert_eq!(logs[3], "3.00 0.00\t90.0");
    assert_eq!(logs[4], "1.60");
}

#[test]
fn rotate_needle_returns_and_counter_counts() {
    let logs = run(r#"
        local scene = m.Scene()
        local s = m.Speedometer()
        local label = m.Tex('0')
        scene:add(s, label)
        scene:play(m.RotateNeedle(s, -1, { run_time = 2 }), m.IncrementNumber(label, { run_time = 8 }))
        print(string.format('%.1f', math.deg(s:get_needle_angle())))
        print(label.text)
        scene:install()
    "#);
    assert_eq!(logs[0], "-150.0");
    assert_eq!(logs[1], "$7$");
}

#[test]
fn vertical_lines_and_tangents_follow_the_graph() {
    let logs = run(r#"
        local axes = m.GraphAxes({ x_min = -1, x_max = 9, x_axis_width = 9, y_min = 0, y_max = 25,
          y_axis_height = 6, y_tick_frequency = 5 })
        local graph = axes:get_graph(function(t) return t * (8 - t) end, { x_range = { 0, 8 } })
        local line = axes:get_vertical_line_to_graph(4, graph)
        local top = line:get_end()
        local _, y = axes:p2c(top)
        print(string.format('%.2f', y), line:get_start()[2] == axes:c2p(4, 0)[2])
        print(string.format('%.3f', axes:slope_of_tangent(1, graph)))
        print(string.format('%.3f', axes:angle_of_tangent(4, graph)))
        local dashed = axes:get_vertical_line_to_graph(2, graph, { line_class = m.DashedLine })
        print(dashed.dash_length ~= nil)
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "16.00\ttrue");
    assert_eq!(logs[1], "6.000");
    assert_eq!(logs[2], "0.000");
    assert_eq!(logs[3], "true");
}
