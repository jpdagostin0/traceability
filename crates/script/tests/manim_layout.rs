//! Layout helpers: shift_onto_screen, space_out_submobjects, add_to_back,
//! the unit interval and GraphScene ticks from x_leftmost_tick.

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
