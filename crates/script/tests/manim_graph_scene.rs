//! GraphScene's helpers on axes: secant slope groups (labels, sliding
//! and shrinking along the graph), vertical lines to a graph, and the
//! tangent's slope, angle and line.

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
fn secant_slope_groups_label_their_legs_and_shrink() {
    let (_, logs) = run(r#"
        local scene = m.Scene()
        local axes = m.GraphAxes({ x_min = 0, x_max = 10, y_min = 0, y_max = 10 })
        local graph = axes:get_graph(function(x) return x * x / 4 end)
        local g = axes:get_secant_slope_group(2, graph, { dx = 2, dx_label = 'dx', df_label = 'df',
          dx_line_color = m.GREEN, df_line_color = m.YELLOW, secant_line_color = m.MAROON_B })
        print(g:len(), g.dx_label ~= nil, g.secant_line ~= nil)
        -- dx label under the dx leg, df label right of the df leg.
        print(g.dx_label:get_top()[2] < g.dx_line:get_bottom()[2], g.df_label:get_left()[1] > g.df_line:get_right()[1])
        print(string.format('%.3f', g.dx_line:get_width()))
        scene:add(g)
        scene:animate_secant_slope_group_change(g, { target_dx = 0.5, run_time = 2 })
        print(string.format('%.3f', g.dx_line:get_width()), g.secant_dx, scene:duration())
        local v = axes:get_vertical_line_to_graph(4, graph, { line_class = m.DashedLine, color = m.RED, stroke_width = 2 })
        print(string.format('%.3f', v:get_height()), v.dash_length ~= nil)
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "5\ttrue\ttrue");
    assert_eq!(logs[1], "true\ttrue");
    assert_eq!(logs[2], "1.800");
    assert_eq!(logs[3], "0.450\t0.5\t2");
    // y = 4 on a 6-unit axis of 10.
    assert_eq!(logs[4], "2.400\ttrue");
}

#[test]
fn secant_changes_jump_with_no_run_time() {
    let (_, logs) = run(r#"
        local scene = m.Scene()
        local axes = m.GraphAxes({ x_min = 0, x_max = 6, y_min = 0, y_max = 32, y_tick_frequency = 2 })
        local graph = axes:get_graph(function(t) return 2 ^ t end)
        local g = axes:get_secant_slope_group(3, graph, { dx = 1, dx_label = 'dt', df_label = 'dM' })
        print(g.dx_label ~= nil, g.df_label ~= nil, #g.submobjects)
        print(g.dx_label:get_top()[2] < g.dx_line:get_bottom()[2])
        print(g.df_label:get_left()[1] > g.df_line:get_right()[1])
        scene:add(g)
        local t0 = scene.time
        scene:animate_secant_slope_group_change(g, { target_dx = 0.01, run_time = 2 })
        print(scene.time - t0, g.secant_dx)
        print(string.format('%.3f', g.dx_line:get_width() / (axes:c2p(1, 0)[1] - axes:c2p(0, 0)[1])))
        scene:animate_secant_slope_group_change(g, { target_x = 4, run_time = 0 })
        print(scene.time - t0, g.secant_x)
        local v = axes:get_vertical_line_to_graph(3, graph, { color = m.YELLOW })
        print(string.format('%.3f', v:get_top()[2] - axes:c2p(0, 8)[2]))
        scene:install()
    "#);
    assert_eq!(logs[0], "true\ttrue\t5");
    assert_eq!(logs[1], "true");
    assert_eq!(logs[2], "true");
    assert_eq!(logs[3], "2\t0.01");
    assert_eq!(logs[4], "0.010");
    assert_eq!(logs[5], "2\t4");
    assert_eq!(logs[6], "0.000");
}

#[test]
fn secant_groups_label_their_legs_and_slide() {
    let (mut runtime, logs) = run(r#"
        local scene = m.Scene()
        local axes = m.GraphAxes({ x_min = -1, x_max = 4, y_min = -1, y_max = 10 })
        local graph = axes:get_graph(function(x) return x * x end)
        local ss = axes:get_secant_slope_group(1, graph, { dx = 1, dx_label = 'dx', df_label = 'df' })
        print(ss.dx_label ~= nil, ss.df_label ~= nil, ss.dx_label:get_center()[2] < ss.dx_line:get_center()[2])
        local before = #ss:family_leaves()
        scene:add(ss)
        scene:play(m.SecantSlopeGroupChange(ss, { target_x = 2, target_dx = 0.5, run_time = 2 }))
        local corner = axes:c2p(2.5, 4)
        local d = ss.dx_line:get_end() - corner
        print(#ss:family_leaves() == before, string.format('%.3f', math.abs(d[1]) + math.abs(d[2])))
        print(ss.dx_label:get_width() <= 0.8 * ss.dx_line:get_width() + 1e-9)
        local plain = axes:get_secant_slope_group(0, graph, { include_secant_line = false })
        print(plain:len())
        scene:install()
    "#);
    assert_eq!(logs[0], "true\ttrue\ttrue");
    assert_eq!(logs[1], "true\t0.000");
    assert_eq!(logs[2], "true");
    assert_eq!(logs[3], "2");
    assert!(runtime.frame(1.0).is_ok());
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
        print(ss.secant_x, ss.secant_dx, scene.time)
        scene:animate_secant_slope_group_change(ss, { target_x = 2, target_dx = 1, run_time = 0 })
        print(ss.secant_x, ss.secant_dx, scene.time)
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
fn vertical_lines_reach_the_graph() {
    let (_, logs) = run(r#"
        local axes = m.GraphAxes({ x_min = 0, x_max = 4, y_min = 0, y_max = 4, graph_origin = m.ORIGIN,
          x_axis_width = 4, y_axis_height = 4 })
        local graph = axes:get_graph(function(x) return x / 2 end, { color = m.BLUE })
        local line = axes:get_vertical_line_to_graph(2, graph, { line_class = m.DashedLine })
        print(string.format('%.2f %.2f', line:get_bottom()[2], line:get_top()[2]))
        local lines = axes:get_vertical_lines_to_graph(graph, { x_min = 1, x_max = 3, num_lines = 5 })
        print(lines:len(), string.format('%.2f', lines[5]:get_top()[2]))
        print(axes:get_vertical_line_to_graph(1, graph):get_color() == graph:get_color())
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "0.00 1.00");
    assert_eq!(logs[1], "5\t1.50");
    assert_eq!(logs[2], "true");
}

#[test]
fn secant_groups_slide_along_their_graph() {
    let (_, logs) = run(r#"
        local scene = m.Scene()
        local axes = m.GraphAxes({ x_min = 0, x_max = 4, y_min = 0, y_max = 16, graph_origin = m.ORIGIN,
          x_axis_width = 4, y_axis_height = 16 })
        local graph = axes:get_graph(function(x) return x * x end)
        local ss = axes:get_secant_slope_group(1, graph, { dx = 0.001, secant_line_length = 2 })
        scene:add(ss)
        local function slope(g)
          local line = g.secant_line or g[3]
          local a, b = line:get_start(), line:get_end()
          return (b[2] - a[2]) / (b[1] - a[1])
        end
        print(string.format('%.2f', slope(ss)))
        scene:play(m.SecantSlopeGroupChange(ss, { target_x = 3, run_time = 2 }))
        print(string.format('%.2f', slope(ss)))
        scene:play(m.SecantSlopeGroupChange(ss, { target_x = 2 }))
        print(string.format('%.2f', slope(ss)))
        scene:install()
    "#);
    assert_eq!(logs[0], "2.00");
    assert_eq!(logs[1], "6.00");
    assert_eq!(logs[2], "4.00");
}

#[test]
fn tangents_and_vertical_lines_follow_the_graph() {
    let (_, logs) = run(r#"
        local axes = m.GraphAxes({ x_min = 0, x_max = 4, x_axis_width = 8, y_min = 0, y_max = 16,
          y_axis_height = 8, graph_origin = m.ORIGIN, x_axis_label = '', y_axis_label = '' })
        local graph = axes:get_graph(function(t) return t * t end, { x_range = { 0, 4 } })
        -- Screen units: 2 per x, 0.5 per y, so the slope 2t reads t / 2.
        print(string.format('%.2f %.2f', axes:slope_of_tangent(2, graph, 1e-5),
          math.deg(axes:angle_of_tangent(0, graph, 1e-5))))
        local line = axes:get_vertical_line_to_graph(3, graph, { line_class = 'Line', color = m.RED })
        local a, b = line:get_start(), line:get_end()
        print(a[1], a[2], b[1], b[2], line.dash_length == nil)
        print(axes:get_vertical_line_to_graph(1, graph, { line_class = 'DashedLine' }).dash_length ~= nil)
        print(m.sigmoid_smooth(0), m.sigmoid_smooth(1), m.sigmoid_smooth(0.5),
          m.sigmoid_smooth(0.25, 25) < m.sigmoid_smooth(0.25, 4))
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "1.00 0.00");
    assert_eq!(logs[1], "6\t0\t6\t4.5\ttrue");
    assert_eq!(logs[2], "true");
    assert_eq!(logs[3], "0\t1\t0.5\ttrue");
}

#[test]
fn graph_scene_vertical_lines_and_tangents() {
    let (_, logs) = run(r#"
        local axes = m.GraphAxes({ x_min = -2, x_max = 2, x_axis_width = 8, y_min = -1, y_max = 3,
          y_axis_height = 4, graph_origin = m.ORIGIN, x_axis_label = '', y_axis_label = '' })
        local graph = axes:get_graph(function(x) return x * x end)
        local line = axes:get_vertical_line_to_graph(1, graph, { line_class = 'DashedLine' })
        local a, b = line:get_start_and_end()
        print(a[1], a[2], b[1], b[2], line.dash_length ~= nil)
        print(string.format('%.3f %.3f', axes:slope_of_tangent(1, graph, 1e-6), axes:angle_of_tangent(0, graph, 1e-6)))
        local t = axes:get_tangent_line(1, graph, { length = 2 })
        local s, e = t:get_start_and_end()
        print(string.format('%.3f %.3f', (e[2] - s[2]) / (e[1] - s[1]), t:get_length()))
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "2\t0\t2\t1\ttrue");
    assert_eq!(logs[1], "1.000 0.000");
    assert_eq!(logs[2], "1.000 2.000");
}

#[test]
fn solid_vertical_lines_and_screen_slopes() {
    let (_, logs) = run(r#"
        local axes = m.GraphAxes({ x_min = -1, x_max = 9, x_axis_width = 9, y_min = 0, y_max = 25,
          y_axis_height = 6, y_tick_frequency = 5 })
        local graph = axes:get_graph(function(t) return t * (8 - t) end, { x_range = { 0, 8 } })
        local line = axes:get_vertical_line_to_graph(4, graph)
        local top = line:get_end()
        local _, y = axes:p2c(top)
        print(string.format('%.2f', y), line:get_start()[2] == axes:c2p(4, 0)[2])
        print(string.format('%.3f', axes:slope_of_tangent(1, graph, 1e-6)))
        print(string.format('%.3f', math.abs(axes:angle_of_tangent(4, graph, 1e-6))))
        local dashed = axes:get_vertical_line_to_graph(2, graph, { line_class = m.DashedLine })
        print(dashed.dash_length ~= nil)
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "16.00\ttrue");
    // Slope 6 in coordinates is 6 * (6 / 25) / (9 / 10) on screen.
    assert_eq!(logs[1], "1.600");
    assert_eq!(logs[2], "0.000");
    assert_eq!(logs[3], "true");
}

#[test]
fn vertical_line_combs_reach_the_graph() {
    let (_, logs) = run(r#"
        local axes = m.GraphAxes({ x_min = -1, x_max = 4, y_max = 3 })
        local graph = axes:get_graph(function(x) return x * x / 4 end, { x_range = { -1, 4 } })
        local lines = axes:get_vertical_lines_to_graph(graph, { x_min = 0, x_max = 2, num_lines = 5 })
        print(lines:len())
        local last = lines[5]
        local tx, ty = axes:point_to_coords(last:get_end())
        local _, by = axes:point_to_coords(last:get_start())
        print(string.format('%.2f %.2f %.2f', tx, ty, by))
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "5");
    assert_eq!(logs[1], "2.00 1.00 0.00");
}
