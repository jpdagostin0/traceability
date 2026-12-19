//! Helpers for the Essence of Calculus chapter 2 port: the clock, tangent
//! angles and vertical lines on GraphScene axes, the 2017 sigmoid smooth,
//! the car's front line and turning zooming off again.

use pipeline_script::Runtime;

/// Loads `body` (with `m` the manim module) and returns what it printed.
fn run(body: &str) -> Vec<String> {
    let mut runtime = Runtime::new();
    let source = format!("local m = require 'manim'\n{body}\nfunction pipeline.draw() end");
    runtime
        .load(&source)
        .unwrap_or_else(|e| panic!("{e}\n{source}"));
    runtime.take_logs()
}

#[test]
fn clock_hands_turn_as_time_passes() {
    let logs = run(r#"
        local scene = m.Scene()
        local clock = m.Clock():shift(m.RIGHT * 2)
        scene:add(clock)
        local function tip(hand)
          local e = hand:get_end() - clock.circle:get_center()
          return string.format('%.2f %.2f', e[1] + 1e-9, e[2] + 1e-9)
        end
        print(clock:len(), tip(clock.minute_hand), tip(clock.hour_hand))
        scene:play(m.ClockPassesTime(clock, { hours_passed = 3, run_time = 2 }))
        print(scene:duration(), tip(clock.minute_hand), tip(clock.hour_hand))
    "#);
    assert_eq!(logs[0], "4\t0.00 0.80\t0.00 0.50");
    // Three whole turns of the minute hand; the hour hand at three o'clock.
    assert_eq!(logs[1], "2\t0.00 0.80\t0.50 0.00");
}

#[test]
fn tangents_and_vertical_lines_follow_the_graph() {
    let logs = run(r#"
        local axes = m.GraphAxes({ x_min = 0, x_max = 4, x_axis_width = 8, y_min = 0, y_max = 16,
          y_axis_height = 8, graph_origin = m.ORIGIN, x_axis_label = '', y_axis_label = '' })
        local graph = axes:get_graph(function(t) return t * t end, { x_range = { 0, 4 } })
        -- Screen units: 2 per x, 0.5 per y, so the slope 2t reads t / 2.
        print(string.format('%.2f %.2f', axes:slope_of_tangent(2, graph, 1e-5),
          math.deg(axes:angle_of_tangent(0, graph, 1e-5))))
        local line = axes:get_vertical_line_to_graph(3, graph, { line_class = 'Line', color = m.RED })
        local a, b = line:get_start(), line:get_end()
        print(a[1], a[2], b[1], b[2], line.dash_length == nil)
        print(axes:get_vertical_line_to_graph(1, graph).dash_length ~= nil)
        print(m.sigmoid_smooth(0), m.sigmoid_smooth(1), m.sigmoid_smooth(0.5),
          m.sigmoid_smooth(0.25, 25) < m.sigmoid_smooth(0.25, 4))
    "#);
    assert_eq!(logs[0], "1.00 0.00");
    assert_eq!(logs[1], "6\t0\t6\t4.5\ttrue");
    assert_eq!(logs[2], "true");
    assert_eq!(logs[3], "0\t1\t0.5\ttrue");
}

#[test]
fn graph_axis_labels_stay_inside_the_frame() {
    let logs = run(r#"
        local axes = m.GraphAxes({ x_min = 0, x_max = 10, graph_origin = m.DOWN * 2.5 + m.LEFT * 5,
          x_axis_label = 'Time (seconds)' })
        print(axes.x_axis_label_mob:get_right()[1] <= m.FRAME_WIDTH / 2 - 0.1 + 1e-9)
    "#);
    assert_eq!(logs[0], "true");
}

#[test]
fn car_front_line_and_zooming_off() {
    let logs = run(r#"
        local car = m.Car():move_to(m.ORIGIN)
        local line = car:get_front_line()
        print(math.abs(line:get_start()[1] - car:get_right()[1]) < 1e-9, line:get_height() > car:get_height())
        print(car:copy():get_tires():len())
        local scene = m.ZoomedScene()
        scene:activate_zooming()
        local shown = #scene.mobjects
        scene:disactivate_zooming()
        print(shown, #scene.mobjects, scene.zoom_activated)
    "#);
    assert_eq!(logs[0], "true\ttrue");
    assert_eq!(logs[1], "2");
    assert_eq!(logs[2], "2\t0\tfalse");
}
