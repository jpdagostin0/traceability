//! Props of the car scenes: the clock, the car's front line and tires.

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
