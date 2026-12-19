//! GraphScene's secant-slope tools: labelled secant groups, sliding and
//! shrinking them, and vertical lines to a graph.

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
fn secant_groups_carry_labels_and_animate_to_targets() {
    let logs = run(r#"
        local scene = m.Scene()
        local axes = m.GraphAxes({ x_min = 0, x_max = 6, y_min = 0, y_max = 32, y_tick_frequency = 2 })
        local graph = axes:get_graph(function(t) return 2 ^ t end)
        local g = axes:get_secant_slope_group(3, graph, { dx = 1, dx_label = 'dt', df_label = 'dM' })
        print(g.dx_label ~= nil, g.df_label ~= nil, #g.submobjects)
        print(g.dx_label:get_top()[2] < g.dx_line:get_bottom()[2])
        print(g.df_label:get_left()[1] > g.df_line:get_right()[1])
        scene:add(g)
        local t0 = scene.time
        axes:animate_secant_slope_group_change(scene, g, { target_dx = 0.01, run_time = 2 })
        print(scene.time - t0, g.dx)
        print(string.format('%.3f', g.dx_line:get_width() / (axes:c2p(1, 0)[1] - axes:c2p(0, 0)[1])))
        axes:animate_secant_slope_group_change(scene, g, { target_x = 4, run_time = 0 })
        print(scene.time - t0, g.x)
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
