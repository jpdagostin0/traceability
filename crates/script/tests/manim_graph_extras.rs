//! GraphScene helpers added for the chapter 9 port: vertical lines to a
//! graph, sliding secant groups, the unit interval, `shift_onto_screen`
//! and `add_to_back`.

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
fn vertical_lines_reach_the_graph() {
    let logs = run(r#"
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
    let logs = run(r#"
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
        scene:play(axes:animate_secant_slope_group_change(ss, { target_x = 3, run_time = 2 }))
        print(string.format('%.2f', slope(ss)))
        scene:play(axes:animate_secant_slope_group_change(ss, { target_x = 2 }))
        print(string.format('%.2f', slope(ss)))
        scene:install()
    "#);
    assert_eq!(logs[0], "2.00");
    assert_eq!(logs[1], "6.00");
    assert_eq!(logs[2], "4.00");
}

#[test]
fn unit_interval_and_screen_helpers() {
    let logs = run(r#"
        local unit = m.UnitInterval({ unit_size = 6 })
        print(string.format('%.1f', unit:get_width()), unit.ticks:len())
        local square = m.Square({ side_length = 1 }):move_to(m.RIGHT * 7.5 + m.UP * 4)
        square:shift_onto_screen()
        local c = square:get_center()
        print(c[1] < m.FRAME_X_RADIUS - 0.5, c[2] < m.FRAME_Y_RADIUS - 0.5)
        local a, b = m.Dot(), m.Circle()
        local g = m.VGroup(a)
        g:add_to_back(b)
        print(g[1] == b, g[2] == a)
        local axes = m.GraphAxes({ x_min = -1, x_max = 2 * math.pi, x_tick_frequency = math.pi / 2,
          x_leftmost_tick = 0 })
        print(axes.x_axis.ticks:len(), string.format('%.2f', axes.x_axis.ticks[1]:get_center()[1] - axes:c2p(0, 0)[1]))
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "6.0\t11");
    assert_eq!(logs[1], "true\ttrue");
    assert_eq!(logs[2], "true\ttrue");
    assert_eq!(logs[3], "5\t0.00");
}

#[test]
fn tex_typesets_in_display_style_on_request() {
    let logs = run(r#"
        local one = m.Tex('\\frac{1}{2}', { display = true })
        local parts = m.Tex('{1', '\\over', '2}', { display = true })
        local plain = m.Tex('{1', '\\over', '2}')
        print(one.text:find('^%$\\displaystyle ') ~= nil, parts[1].text:find('^%$\\displaystyle ') ~= nil,
          plain[1].text:find('displaystyle') == nil)
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "true\ttrue\ttrue");
}

#[test]
fn graph_labels_stay_on_screen() {
    let logs = run(r#"
        local axes = m.GraphAxes({ x_min = -1, x_max = 8, x_axis_width = 14, graph_origin = m.LEFT * 6 })
        local graph = axes:get_graph(function(x) return 1 end)
        local label = axes:get_graph_label(graph, '\\sin(x)', { direction = m.RIGHT })
        print(label:get_right()[1] <= m.FRAME_X_RADIUS)
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "true");
}
