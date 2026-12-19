//! Box solids made of flat faces: Prism and Cube.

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
fn prisms_have_six_shaded_faces_front_last() {
    let (_, logs) = run(r#"
        local wall = m.Prism({ dimensions = { 0.3, 5, 5 }, fill_color = m.RED, fill_opacity = 1 })
        print(wall:len(), string.format('%.2f %.2f %.2f', wall:get_width(), wall:get_height(), wall:get_depth()))
        local front, back = wall[6], wall[1]
        print(front:get_center()[3], back:get_center()[3])
        print(front.fill_color[1] > back.fill_color[1], front.fill_opacity)
        wall:rotate(math.pi / 12, { axis = m.UP })
        local plus_x = wall[4]
        wall:sort_faces_back_to_front()
        print(string.format('%.3f', wall:get_depth()) ~= '5.000', wall[1] == back, wall[2] == plus_x, wall[6] == front)
        local cube = m.Cube({ side_length = 1 })
        print(string.format('%.2f', cube:get_depth()))
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "6\t0.30 5.00 5.00");
    assert_eq!(logs[1], "2.5\t-2.5");
    assert_eq!(logs[2], "true\t1");
    // Turned about UP, the +x face looks away: it is drawn right after the back.
    assert_eq!(logs[3], "true\ttrue\ttrue\ttrue");
    assert_eq!(logs[4], "1.00");
}
