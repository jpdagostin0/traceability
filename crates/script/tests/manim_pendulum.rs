//! The 2019 diffyq Pendulum, GravityVector and ThetaVsTAxes.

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
fn pendulum_hangs_at_its_angle() {
    let logs = run(r#"
        local p = m.Pendulum({ initial_theta = math.pi / 2, top_point = m.ORIGIN, length = 2 })
        local w = p.weight:get_center()
        print(string.format('%.2f %.2f', w[1] + 0, w[2] + 1e-9))
        p:set_theta(0)
        w = p.weight:get_center()
        print(string.format('%.2f %.2f', w[1] + 0, w[2] + 1e-9))
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "2.00 0.00");
    assert_eq!(logs[1], "0.00 -2.00");
}

#[test]
fn pendulum_swings_over_scene_time() {
    let logs = run(r#"
        local p = m.Pendulum({ initial_theta = 0.3, damping = 0, gravity = 9.8, length = 9.8 })
        local scene = m.Scene()
        scene:add(p)
        p:start_swinging(scene)
        scene:wait(math.pi)
        p:end_swinging(scene)
        -- g / L = 1: half a period (pi s) later it is at about -0.3.
        print(string.format('%.2f', p:get_theta()))
        print(string.format('%.2f', p:get_theta(math.pi / 2)))
        local axes = m.ThetaVsTAxes()
        local graph = axes:get_live_drawn_graph(p, 0)
        local g = m.GravityVector(p, { with_components = true })
        scene:add(axes, graph, g)
        scene:wait(1)
        scene:install()
    "#);
    assert_eq!(logs[0], "-0.30");
    assert_eq!(logs[1], "0.00");
}

#[test]
fn pendulum_follows_a_tracker() {
    let logs = run(r#"
        local p = m.Pendulum({ initial_theta = 0, top_point = m.ORIGIN, length = 1 })
        local scene = m.Scene()
        local tracker = m.ValueTracker(0)
        scene:add(p)
        p:follow(scene, tracker)
        scene:play(m.ChangeValue(tracker, math.pi / 2))
        print(string.format('%.2f', p:get_theta()))
        p:unfollow(scene)
        local w = p.weight:get_center()
        print(string.format('%.2f %.2f', w[1], w[2] + 1e-9))
        scene:install()
    "#);
    assert_eq!(logs[0], "1.57");
    assert_eq!(logs[1], "1.00 0.00");
}
