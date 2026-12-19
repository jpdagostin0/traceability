//! GraphScene labels kept on screen: graph labels at the rightmost point
//! inside the frame, shifted back onto the screen, and axis labels.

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

#[test]
fn graph_labels_stay_on_screen() {
    let (_, logs) = run(r#"
        local axes = m.GraphAxes({ x_min = -1, x_max = 8, x_axis_width = 14, graph_origin = m.LEFT * 6 })
        local graph = axes:get_graph(function(x) return 1 end)
        local label = axes:get_graph_label(graph, '\\sin(x)', { direction = m.RIGHT })
        print(label:get_right()[1] <= m.FRAME_X_RADIUS)
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "true");
}

#[test]
fn graph_axis_labels_stay_inside_the_frame() {
    let (_, logs) = run(r#"
        local axes = m.GraphAxes({ x_min = 0, x_max = 10, graph_origin = m.DOWN * 2.5 + m.LEFT * 5,
          x_axis_label = 'Time (seconds)' })
        print(axes.x_axis_label_mob:get_right()[1] <= m.FRAME_WIDTH / 2 - 0.1 + 1e-9)
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "true");
}

#[test]
fn labels_of_steep_graphs_sit_beside_them_inside_the_frame() {
    let (_, logs) = run(r#"
        local axes = m.GraphAxes({ x_min = 0, x_max = 10, y_min = 0, y_max = 10 })
        local graph = axes:get_graph(function(x) return x * x end)
        local label = axes:get_graph_label(graph, m.Square({ side_length = 1 }))
        -- Not pushed down onto the curve: its corner is still beside a graph point.
        local corner = label:get_corner(m.DL) - m.vec(m.MED_SMALL_BUFF, m.MED_SMALL_BUFF, 0)
        local x = axes:p2c(corner)
        print(label:get_top()[2] <= m.FRAME_Y_RADIUS - 0.5 + 1e-9,
          math.abs(axes:i2gp(x, graph)[2] - corner[2]) < 1e-6)
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "true\ttrue");
}
