//! Layout helpers: shift_onto_screen, space_out_submobjects, add_to_back,
//! arrange_in_grid, the unit interval and GraphScene ticks from
//! x_leftmost_tick.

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

#[test]
fn shift_onto_screen_and_space_out() {
    let logs = run(r#"
        local sq = m.Square({ side_length = 1 }):move_to(m.vec(8, -5, 0))
        sq:shift_onto_screen()
        local c = sq:get_center()
        print(string.format('%.2f %.2f', c[1], c[2]))
        local inside = m.Square({ side_length = 1 })
        inside:shift_onto_screen()
        print(inside:get_center()[1])
        local g = m.VGroup(m.Square({ side_length = 1 }), m.Square({ side_length = 1 }):shift(m.RIGHT * 2))
        g:space_out_submobjects(2)
        print(string.format('%.2f %.2f %.2f', g[1]:get_width(), g[1]:get_center()[1], g[2]:get_center()[1]))
        function pipeline.draw() end
    "#);
    // The frame is 14.22 x 8: the square's right edge lands 0.5 inside.
    assert_eq!(logs[0], "6.11 -3.00");
    assert_eq!(logs[1], "0");
    assert_eq!(logs[2], "1.00 -1.00 3.00");
}

#[test]
fn grid_fills_columns_on_an_edge() {
    let logs = run(r#"
        local a, b = m.Square({ side_length = 1 }), m.Square({ side_length = 1 })
        local c, d = m.Square({ side_length = 2 }), m.Square({ side_length = 1 })
        local g = m.VGroup(a, b, c, d)
        g:arrange_in_grid({ h_buff = 1, v_buff = 3, aligned_edge = m.LEFT, fill_rows_first = false })
        local function f(x) return string.format('%.1f', x) end
        -- Cells are 2 wide and tall: columns 3 apart, rows 5; a, b are column 1.
        print(f(c:get_left()[1] - a:get_left()[1]), f(a:get_center()[2] - b:get_center()[2]),
          f(d:get_left()[1] - b:get_left()[1]))
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "3.0\t5.0\t3.0");
}
