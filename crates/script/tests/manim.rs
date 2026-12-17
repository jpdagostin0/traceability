//! The built-in `manim` library: rate functions, scene timing, and the
//! state of mobjects at any time under Create, Transform and ApplyMatrix.

use pipeline_script::{Frame, Runtime};

/// Loads `body` after `local m = require 'manim'` and returns the runtime
/// and the lines it printed while loading.
fn load(body: &str) -> (Runtime, Vec<String>) {
    let mut runtime = Runtime::new();
    let source = format!(
        "local m = require 'manim'\n{body}\nif not pipeline.draw then function pipeline.draw() end end"
    );
    runtime
        .load(&source)
        .unwrap_or_else(|e| panic!("{e}\n{source}"));
    let logs = runtime.take_logs();
    (runtime, logs)
}

fn numbers(line: &str) -> Vec<f64> {
    line.split_whitespace()
        .map(|n| n.parse().unwrap_or_else(|_| panic!("{line}")))
        .collect()
}

fn close(a: f64, b: f64) -> bool {
    (a - b).abs() < 1e-9
}

fn bounds(frame: &Frame) -> ([f32; 3], [f32; 3]) {
    frame.drawing.positions.iter().fold(
        ([f32::INFINITY; 3], [f32::NEG_INFINITY; 3]),
        |(lo, hi), p| {
            (
                std::array::from_fn(|i| lo[i].min(p[i])),
                std::array::from_fn(|i| hi[i].max(p[i])),
            )
        },
    )
}

#[test]
fn rate_functions_match_manim() {
    let (_, logs) = load(
        "for _, t in ipairs({ 0, 0.25, 0.5, 1 }) do
           print(m.linear(t), m.smooth(t), m.there_and_back(t), m.rush_into(t), m.rush_from(t),
             m.double_smooth(t))
         end",
    );
    let rows: Vec<Vec<f64>> = logs.iter().map(|l| numbers(l)).collect();
    // smooth(t) = t^3 (10 s^2 + 5 s t + t^2), s = 1 - t
    let smooth = |t: f64| {
        let s = 1.0 - t;
        t * t * t * (10.0 * s * s + 5.0 * s * t + t * t)
    };
    for (row, t) in rows.iter().zip([0.0, 0.25, 0.5, 1.0]) {
        assert!(close(row[0], t));
        assert!(close(row[1], smooth(t)));
        let back = if t < 0.5 { 2.0 * t } else { 2.0 - 2.0 * t };
        assert!(close(row[2], smooth(back)));
        assert!(close(row[3], 2.0 * smooth(t / 2.0)));
        assert!(close(row[4], 2.0 * smooth((t + 1.0) / 2.0) - 1.0));
    }
    assert!(close(rows[2][1], 0.5) && close(rows[2][2], 1.0) && close(rows[2][5], 0.5));
}

#[test]
fn colours_follow_manim() {
    let (_, logs) = load(
        "print(m.BLUE == 0x58C4DD, m.BLUE_E == 0x1C758A, m.YELLOW == 0xFFFF00, m.GRAY == m.GREY)
         print(string.format('%06x', m.interpolate_color(m.BLACK, m.WHITE, 0.5)))",
    );
    assert_eq!(logs, ["true\ttrue\ttrue\ttrue", "808080"]);
}

#[test]
fn scene_time_adds_up_plays_and_waits() {
    let (runtime, logs) = load(
        "local scene = m.Scene()
         local d = m.Dot()
         scene:play(m.FadeIn(d))
         scene:play(m.Create(m.Circle()), m.FadeOut(d), { run_time = 2.5 })
         scene:wait(0.5)
         scene:play(m.AnimationGroup(m.Create(m.Square(), { run_time = 1 }),
           m.Create(m.Square(), { run_time = 1 }), { lag_ratio = 0.5 }))
         print(scene:duration())
         scene:install()",
    );
    assert_eq!(logs, ["5.5"]);
    let config = &runtime.info().unwrap().config;
    assert_eq!(config.duration, 5.5);
    assert!(!config.looping);
    assert_eq!(
        config.view.projection,
        pipeline_script::config::Projection::Orthographic
    );
    // One key: the 8 unit tall front view.
    assert_eq!(config.camera.len(), 1);
    let key = config.camera[0];
    let height = 2.0 * key.radius * (std::f64::consts::PI / 8.0).tan();
    assert!((height - 8.0).abs() < 1e-9 && key.yaw == 0.0 && key.pitch == 0.0);
}

#[test]
fn create_draws_a_line_progressively() {
    let (mut runtime, _) = load(
        "local scene = m.Scene()
         scene:play(m.Create(m.Line({ 0, 0, 0 }, { 4, 0, 0 })), { rate_func = m.linear, run_time = 2 })
         scene:wait(1)
         scene:install()",
    );
    for (time, end) in [(0.5, 1.0), (1.0, 2.0), (1.5, 3.0), (2.5, 4.0)] {
        let frame = runtime.frame(time).unwrap();
        let (lo, hi) = bounds(frame);
        assert!((lo[0] - 0.0).abs() < 1e-4, "{time}: {lo:?}");
        assert!((hi[0] - end).abs() < 1e-4, "{time}: {hi:?}");
    }
}

#[test]
fn frames_do_not_depend_on_evaluation_order() {
    let (mut runtime, _) = load(
        "local scene = m.Scene()
         local s = m.Square()
         scene:play(m.Create(s))
         scene:play(m.Transform(s, m.Circle({ radius = 2 })))
         scene:play(s:animate():shift(m.RIGHT):set_color(m.GREEN))
         scene:play(m.FadeOut(s))
         scene:install()",
    );
    let times = [0.3, 1.7, 2.2, 0.9, 3.5, 1.2, 0.3, 2.2];
    let mut seen = std::collections::HashMap::new();
    for t in times {
        let frame = runtime.frame(t).unwrap();
        let mesh = (
            frame.drawing.positions.clone(),
            frame.drawing.colors.clone(),
        );
        let key = (t * 1000.0) as i64;
        if let Some(previous) = seen.get(&key) {
            assert_eq!(previous, &mesh, "t = {t}");
        }
        seen.insert(key, mesh);
    }
}

#[test]
fn transform_interpolates_square_to_circle() {
    let (mut runtime, _) = load(
        "local scene = m.Scene()
         local shape = m.Square({ side_length = 2 })
         scene:add(shape)
         scene:play(m.Transform(shape, m.Circle({ radius = 3 })), { rate_func = m.linear })
         scene:install()",
    );
    // Both start on the right going round anticlockwise, so half way the
    // square's upper right corner is half way to the circle's rightmost point.
    let width = |frame: &Frame| bounds(frame).1[0] as f64;
    assert!((width(runtime.frame(0.0).unwrap()) - 1.02).abs() < 0.05);
    let mid = width(runtime.frame(0.5).unwrap());
    assert!((mid - 2.02).abs() < 0.05, "{mid}");
    assert!((width(runtime.frame(1.0).unwrap()) - 3.02).abs() < 0.05);
}

#[test]
fn apply_matrix_moves_points_in_straight_lines() {
    let (_, logs) = load(
        "local scene = m.Scene()
         local v = m.Vector({ 1, 0 })
         scene:add(v)
         scene:wait(1)
         scene:play(m.ApplyMatrix({ { 1, 3 }, { -2, 0 } }, v), { run_time = 2 })
         for _, t in ipairs({ 0.5, 1, 2, 3, 4 }) do
           local p = scene:evaluate(t, function() return v:get_end() end)
           print(t, p[1], p[2])
         end
         -- After building, the mobject holds its final state.
         print(v:get_end()[1], v:get_end()[2])",
    );
    let rows: Vec<Vec<f64>> = logs.iter().map(|l| numbers(l)).collect();
    let smooth_half = 0.5;
    let expected = [
        (1.0, 0.0),
        (1.0, 0.0),
        (1.0, -2.0 * smooth_half),
        (1.0, -2.0),
        (1.0, -2.0),
    ];
    for (row, (x, y)) in rows.iter().zip(expected) {
        assert!(close(row[1], x) && close(row[2], y), "{row:?}");
    }
    assert_eq!(rows[5], [1.0, -2.0]);
}

#[test]
fn trackers_drive_redrawn_mobjects() {
    let (mut runtime, logs) = load(
        "local scene = m.Scene()
         local x = m.ValueTracker(0)
         local dot = m.always_redraw(function() return m.Dot({ x:get_value(), 0, 0 }) end)
         scene:add(dot)
         scene:wait(1)
         scene:play(m.ChangeValue(x, 4), { rate_func = m.linear, run_time = 2 })
         print(scene:evaluate(0.5, function() return x:get_value() end),
           scene:evaluate(2, function() return x:get_value() end))
         scene:install()",
    );
    assert_eq!(logs, ["0\t2"]);
    let centre = |t: f64, runtime: &mut Runtime| {
        let (lo, hi) = bounds(runtime.frame(t).unwrap());
        (lo[0] + hi[0]) / 2.0
    };
    assert!(centre(0.5, &mut runtime).abs() < 1e-4);
    assert!((centre(2.0, &mut runtime) - 2.0).abs() < 1e-4);
    assert!((centre(3.0, &mut runtime) - 4.0).abs() < 1e-4);
}

#[test]
fn camera_moves_become_keyframes() {
    let (runtime, _) = load(
        "local scene = m.ThreeDScene()
         scene:set_camera_orientation({ phi = 60 * m.DEGREES, theta = -90 * m.DEGREES })
         scene:add(m.ThreeDAxes())
         scene:wait(1)
         scene:move_camera({ phi = 30 * m.DEGREES, theta = 0, run_time = 2 })
         scene:install()",
    );
    let config = &runtime.info().unwrap().config;
    assert_eq!(config.duration, 3.0);
    assert!(config.view.orbit);
    let at = |time: f64| pipeline_script::camera_path::pose_at(&config.camera, time).unwrap();
    use std::f64::consts::FRAC_PI_2;
    // theta = -90 degrees faces +y from -y: yaw 0; pitch = 90 - phi.
    let start = at(0.5);
    assert!(
        start.yaw.abs() < 1e-6 && (start.pitch - (FRAC_PI_2 - 60f64.to_radians())).abs() < 1e-6
    );
    let end = at(3.0);
    assert!((end.pitch - (FRAC_PI_2 - 30f64.to_radians())).abs() < 1e-6);
    // theta = 0 looks from +x: yaw 90 degrees.
    assert!((end.yaw - FRAC_PI_2).abs() < 1e-6, "{end:?}");
    let mid = at(2.0);
    assert!(mid.pitch > start.pitch && mid.pitch < end.pitch, "{mid:?}");
}

#[test]
fn project_files_shadow_the_built_in_library() {
    let mut runtime = Runtime::new();
    let mut files = pipeline_script::Files::new();
    files
        .insert("manim.lua", b"return { mine = true }".to_vec())
        .unwrap();
    runtime.set_files(files);
    runtime
        .load("assert(require('manim').mine) function pipeline.draw() end")
        .unwrap();
}
