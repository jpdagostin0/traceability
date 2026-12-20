//! Zoomed scenes: displays that keep stroke widths (2017 manim's zoomed
//! camera) and turning zooming off again.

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
fn zoomed_cameras_can_keep_strokes_thin() {
    // A 4-wide line through the zoomed frame shows in the display (centre
    // (64/9 - 2, 2)) 0.04 thick, not magnified 3 / 0.45 times.
    let mut runtime = Runtime::new();
    runtime
        .load(
            "local m = require 'manim'
             local scene = m.ZoomedScene({ zoomed_camera_config = { magnify_strokes = false } })
             scene:add(m.Line({ -1, 0, 0 }, { 1, 0, 0 }, { stroke_width = 4 }))
             scene:activate_zooming()
             scene:wait(1)
             scene:install()",
        )
        .unwrap();
    let (cx, cy) = (64.0 / 9.0 - 2.0, 2.0);
    let frame = runtime.frame(0.5).unwrap();
    let ribbon: Vec<f64> = frame
        .drawing
        .indices
        .iter()
        .map(|&i| frame.drawing.positions[i as usize])
        .filter(|p| f64::from(p[0]) > cx - 1.4 && (f64::from(p[1]) - cy).abs() < 0.5)
        .map(|p| (f64::from(p[1]) - cy).abs())
        .collect();
    assert!(!ribbon.is_empty());
    let half = ribbon.iter().copied().fold(0.0, f64::max);
    assert!((half - 0.02).abs() < 1e-4, "{ribbon:?}");
}

#[test]
fn zoomed_cameras_may_keep_stroke_widths() {
    let (mut runtime, logs) = run(r#"
        local scene = m.ZoomedScene()
        local camera = scene:add_zoomed_camera({ zoom_factor = 0.1,
          zoomed_camera_config = { magnify_strokes = false } })
        print(camera.magnify_strokes, scene.zoomed_camera.magnify_strokes)
        scene:add(m.Line(m.LEFT, m.RIGHT))
        scene:activate_zooming({ camera = camera })
        scene:wait()
        scene:install()
    "#);
    assert_eq!(logs[0], "false\ttrue");
    assert!(runtime.frame(0.5).is_ok());
}

#[test]
fn zoomed_displays_can_keep_stroke_widths() {
    // A 4-wide line under a frame of zoom factor 0.15 is 3 / 0.45 times
    // thicker in the display by default, and as thick as outside it without
    // stroke magnification.
    let half_width = |magnify: bool| -> f64 {
        let (mut runtime, _) = run(&format!(
            "local scene = m.ZoomedScene({{ zoomed_camera_config = {{ magnify_strokes = {magnify} }} }})
             scene:add(m.Line({{ -1, 0, 0 }}, {{ 1, 0, 0 }}, {{ stroke_width = 4 }}))
             scene:activate_zooming()
             scene:play(scene.zoomed_camera.frame:animate():shift({{ 0, 0.1, 0 }}))
             scene:install()"
        ));
        let frame = runtime.frame(0.0).unwrap();
        let cy = 2.0;
        let cx = 64.0 / 9.0 - 2.0;
        let used: std::collections::BTreeSet<u32> = frame.drawing.indices.iter().copied().collect();
        used.iter()
            .map(|&i| frame.drawing.positions[i as usize])
            .filter(|p| (f64::from(p[0]) - cx).abs() < 1.6 && (f64::from(p[1]) - cy).abs() < 1.0)
            .map(|p| (f64::from(p[1]) - cy).abs())
            .fold(0.0, f64::max)
    };
    let magnified = half_width(true);
    let kept = half_width(false);
    assert!(
        (magnified - 0.04 * 3.0 / 0.45 / 2.0).abs() < 1e-3,
        "{magnified}"
    );
    assert!((kept - 0.04 / 2.0).abs() < 1e-3, "{kept}");
}

#[test]
fn zoomed_displays_can_leave_mobjects_out() {
    // A horizontal line through the frame shows in the display (centred at
    // (64/9 - 2, 2)) unless it is hidden from zoomed cameras; the main view
    // still draws it.
    let count = |hide: bool| -> (usize, usize) {
        let (mut runtime, _) = run(&format!(
            "local scene = m.ZoomedScene()
             local line = m.Line({{ -1, 0, 0 }}, {{ 1, 0, 0 }}, {{ stroke_width = 4 }})
             if {hide} then line:hide_in_zoomed_cameras() end
             scene:add(line)
             scene:activate_zooming()
             scene:wait(1)
             scene:install()"
        ));
        let frame = runtime.frame(0.5).unwrap();
        let (cx, cy) = (64.0 / 9.0 - 2.0, 2.0);
        let points: Vec<[f32; 3]> = frame
            .drawing
            .indices
            .iter()
            .map(|&i| frame.drawing.positions[i as usize])
            .collect();
        let in_display = points
            .iter()
            .filter(|p| (f64::from(p[0]) - cx).abs() < 1.6 && (f64::from(p[1]) - cy).abs() < 0.3)
            .count();
        let in_main = points
            .iter()
            .filter(|p| f64::from(p[0]).abs() <= 1.0 && f64::from(p[1]).abs() < 0.1)
            .count();
        (in_display, in_main)
    };
    let (shown, main_shown) = count(false);
    let (hidden, main_hidden) = count(true);
    assert!(shown > 0, "{shown}");
    assert_eq!(hidden, 0);
    assert!(
        main_shown > 0 && main_hidden == main_shown,
        "{main_shown} {main_hidden}"
    );
}
