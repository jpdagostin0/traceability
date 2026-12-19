//! Long manim scenes: timeline sections and camera keys that stay sparse
//! when the camera moves only now and then.

use pipeline_script::Runtime;
use pipeline_script::camera_path::pose_at;

fn load(body: &str) -> Runtime {
    let mut runtime = Runtime::new();
    let source = format!("local m = require 'manim'\n{body}");
    runtime
        .load(&source)
        .unwrap_or_else(|e| panic!("{e}\n{source}"));
    runtime
}

#[test]
fn sections_reach_the_timeline() {
    let runtime = load(
        "local scene = m.Scene()
         scene:section('Opening', { source = 14 })
         scene:wait(3)
         scene:section('Rings')
         scene:wait(2)
         scene:install()",
    );
    let sections = &runtime.info().unwrap().config.sections;
    let got: Vec<_> = sections
        .iter()
        .map(|s| (s.time, s.name.as_str(), s.source))
        .collect();
    assert_eq!(got, [(0.0, "Opening", Some(14.0)), (3.0, "Rings", None)]);
}

#[test]
fn camera_keys_cover_only_the_moves() {
    let runtime = load(
        "local scene = m.ThreeDScene()
         scene:set_camera_orientation({ phi = 1, theta = 0 })
         scene:wait(300)
         scene:move_camera({ phi = 0.5, run_time = 2 })
         scene:wait(300)
         scene:install()",
    );
    let config = &runtime.info().unwrap().config;
    // A key at 0, one before and after the move, and 15 a second in it.
    assert!(config.camera.len() < 40, "{} keys", config.camera.len());
    let pitch = |t: f64| pose_at(&config.camera, t).unwrap().pitch;
    let start = pitch(0.0);
    // Still during the holds, moved after the move.
    assert!((pitch(150.0) - start).abs() < 1e-9);
    assert!((pitch(299.9) - start).abs() < 1e-9);
    let end = pitch(302.0);
    assert!((end - start).abs() > 0.4);
    assert!((pitch(450.0) - end).abs() < 1e-9);
    assert!((pitch(602.0) - end).abs() < 1e-9);
}

#[test]
fn sections_keep_pace_with_the_video() {
    let runtime = load(
        "local scene = m.Scene()
         scene:section('Opening', { source = 14 })
         scene:wait(3)
         -- 20 s of video: the scene waits 17 more.
         scene:section('Circle', { source = 34 })
         scene:wait(30)
         -- Already past: no wait.
         scene:section('Rings', { source = 40 })
         scene:wait(1)
         scene:sync(45)
         scene:install()",
    );
    let config = &runtime.info().unwrap().config;
    let times: Vec<_> = config.sections.iter().map(|s| s.time).collect();
    assert_eq!(times, [0.0, 20.0, 50.0]);
    assert_eq!(config.duration, 55.0);
}

#[test]
fn copies_and_snapshots_share_points_until_they_change() {
    let runtime = load(
        "local scene = m.Scene()
         local a = m.Square()
         local b = a:copy()
         b:shift(m.RIGHT * 2)
         print(a:get_center()[1], b:get_center()[1])
         -- 300 recolourings of 30 rings: snapshots share the rings' points.
         local rings = m.VGroup()
         for k = 1, 30 do rings:add(m.Annulus({ inner_radius = k * 0.1, outer_radius = k * 0.1 + 0.1 })) end
         scene:add(rings)
         for i = 1, 300 do
           scene:play(rings:animate():set_fill(i % 2 == 0 and m.BLUE or m.GREEN), { run_time = 0.1 })
         end
         scene:install()",
    );
    let mib = runtime.memory() as f64 / f64::from(1 << 20);
    // Copying the points per snapshot took over 100 MiB.
    assert!(mib < 60.0, "{mib:.1} MiB");
}

#[test]
fn skipping_reaches_end_states_without_time() {
    let runtime = load(
        "local scene = m.Scene()
         local sq = m.Square()
         scene:force_skipping()
         scene:play(m.Create(sq))
         scene:play(sq:animate():shift(m.RIGHT * 2), { run_time = 3 })
         scene:wait(5)
         scene:revert_to_original_skipping_status()
         print(scene:duration(), sq:get_center()[1])
         scene:play(sq:animate():shift(m.UP))
         scene:install()",
    );
    let config = &runtime.info().unwrap().config;
    assert_eq!(config.duration, 1.0);
}

#[test]
fn transforms_to_more_rectangles_keep_drawing_them() {
    let mut runtime = load(
        "local scene = m.Scene()
         local axes = m.GraphAxes({ x_min = 0, x_max = 4, y_min = 0, y_max = 20 })
         local graph = axes:get_graph(function(r) return 2 * math.pi * r end)
         local rects = axes:get_riemann_rectangles(graph, { x_min = 0, x_max = 3, dx = 0.1 })
         scene:add(rects)
         scene:wait()
         local thinner = axes:get_riemann_rectangles(graph, { x_min = 0, x_max = 3, dx = 0.05, stroke_width = 0.5 })
         scene:play(m.Transform(rects, thinner, { lag_ratio = 0.5, run_time = 2 }))
         scene:wait()
         scene:install()",
    );
    let before = runtime.frame(0.5).unwrap().drawing.triangle_count();
    let during = runtime.frame(2.0).unwrap().drawing.triangle_count();
    let after = runtime.frame(3.5).unwrap().drawing.triangle_count();
    assert!(after >= before && during > 0, "{before} {during} {after}");
}

#[test]
fn playing_updaters_does_not_grow_the_timeline() {
    let mut runtime = load(
        "local scene = m.Scene()
         local axes = m.GraphAxes({ x_max = 4, y_min = 0, y_max = 15 })
         local graph = axes:get_graph(function(x) return x * x end)
         local rects = axes:get_riemann_rectangles(graph, { x_min = 0, x_max = 3, dx = 3 / 96 })
         scene:add(rects)
         scene:play(m.UpdateFromAlphaFunc(rects, function(r, alpha)
           local x = 3 - alpha
           r:become(axes:get_riemann_rectangles(graph, { x_min = 0, x_max = x, dx = x / 96 }))
         end, { run_time = 10 }))
         function pipeline.draw(pl)
           scene:draw(pl, pipeline.timeline.getTime())
           local n = 0
           for _ in pairs(scene.dirty) do n = n + 1 end
           print(n)
         end
         scene:install()",
    );
    runtime.frame(1.0).unwrap();
    let before = runtime.take_logs();
    for i in 0..50 {
        runtime.frame(1.0 + f64::from(i) * 0.1).unwrap();
    }
    let after = runtime.take_logs();
    assert_eq!(
        before.last(),
        after.last(),
        "playing marked mobjects changed"
    );
}
