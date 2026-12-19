//! GraphScene's moving secant slope groups and manim's frame rectangles.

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
fn secant_slope_groups_slide_along_the_graph() {
    let (_, logs) = run(r#"
        local scene = m.Scene()
        local axes = m.GraphAxes({ x_min = 0, x_max = 10 })
        local graph = axes:get_graph(function(x) return 0.5 * x end, { x_range = { 0, 10 } })
        local ss = axes:get_secant_slope_group(1, graph, { dx = 0.5, secant_line_color = m.YELLOW })
        scene:add(axes, graph, ss)
        local before = ss.dx_line:get_start()
        scene:animate_secant_slope_group_change(ss, { target_x = 4, run_time = 2 })
        local after = ss.dx_line:get_start()
        print(string.format('%.3f %.3f', after[1] - before[1], axes:c2p(4, 0)[1] - axes:c2p(1, 0)[1]))
        print(ss.x, ss.dx, scene.time)
        scene:animate_secant_slope_group_change(ss, { target_x = 2, target_dx = 1, run_time = 0 })
        print(ss.x, ss.dx, scene.time)
        print(string.format('%.3f', ss.dx_line:get_length()))
        print(string.format('%.3f', ss.dx_line:get_length() - (axes:c2p(1, 0)[1] - axes:c2p(0, 0)[1])))
        scene:install()
    "#);
    let parts: Vec<&str> = logs[0].split(' ').collect();
    assert_eq!(parts[0], parts[1], "{logs:?}");
    assert_eq!(logs[1], "4\t0.5\t2");
    assert_eq!(logs[2], "2\t1\t2");
    assert_eq!(logs[4], "0.000");
}

#[test]
fn secant_change_plays_added_animations() {
    let (mut runtime, logs) = run(r#"
        local scene = m.Scene()
        local axes = m.GraphAxes()
        local graph = axes:get_graph(function(x) return x end, { x_range = { 0, 8 } })
        local ss = axes:get_secant_slope_group(1, graph, { dx = 0.01 })
        local dot = m.Dot(m.vec(-6, 3, 0))
        scene:add(graph, ss, dot)
        scene:animate_secant_slope_group_change(ss, {
          target_x = 7, run_time = 4, added_anims = { dot:animate({ run_time = 4 }):shift(m.RIGHT * 2) },
        })
        print(scene.time, dot:get_center()[1])
        scene:install()
    "#);
    assert_eq!(logs[0], "4\t-4");
    // Midway the secant is somewhere between its ends.
    assert!(runtime.frame(2.0).is_ok());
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

#[test]
fn graph_labels_stay_inside_the_frame() {
    let (_, logs) = run(r#"
        local scene = m.Scene()
        local axes = m.GraphAxes()
        local graph = axes:get_graph(function(x) return 0.1 * x * (x - 4) * (x - 8) + 4 end)
        local label = axes:get_graph_label(graph, 'f(x)')
        print(label:get_bottom()[2] < 4, label:get_left()[1] < axes:c2p(9.9, 0)[1])
        local low = axes:get_graph(function(x) return 2 end)
        print(string.format('%.2f', axes:get_graph_label(low, 'g'):get_left()[1] - axes:c2p(10, 2)[1]))
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "true\ttrue");
    assert_eq!(logs[1], "0.25");
}
