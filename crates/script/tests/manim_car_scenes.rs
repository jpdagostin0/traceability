//! Props of the car scenes: the clock, the car's front line and tires, the
//! speedometer and the counter.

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
    assert_eq!(logs[1], "$\\displaystyle 7$");
}
