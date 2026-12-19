//! Library pieces added for the implicit differentiation port: box solids,
//! single-creature speech bubbles, and zoomed displays that keep stroke
//! widths (the 2017 manim's zoomed camera).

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

#[test]
fn a_creature_says_something_and_stops() {
    let (mut runtime, logs) = run(r#"
        local scene = m.Scene()
        local randy = m.Randolph():to_corner(m.DL)
        scene:add(randy)
        scene:play(m.PiCreatureSays(randy, 'Give names', { target_mode = 'speaking' }))
        print(randy.mode, randy.bubble.content ~= nil, scene:duration())
        print(randy.bubble:get_center()[2] > randy:get_center()[2])
        scene:play(m.RemovePiCreatureBubble(randy, { target_mode = 'happy' }))
        print(randy.mode, randy.bubble == nil, scene:duration())
        scene:wait()
        scene:install()
    "#);
    assert_eq!(logs[0], "speaking\ttrue\t1.5");
    assert_eq!(logs[1], "true");
    assert_eq!(logs[2], "happy\ttrue\t2.5");
    // The bubble is drawn while it is up and gone after.
    let count = |rt: &mut Runtime, t: f64| rt.frame(t).unwrap().drawing.positions.len();
    let up = count(&mut runtime, 1.6);
    let gone = count(&mut runtime, 3.0);
    // The bubble shows while it fades.
    assert!(count(&mut runtime, 2.0) > gone);
    assert!(up > gone, "{up} {gone}");
}

#[test]
fn zoomed_displays_can_keep_stroke_widths() {
    // A 4-wide line under a frame of zoom factor 0.15 is 3 / 0.45 times
    // thicker in the display by default, and as thick as outside it without
    // stroke magnification.
    let half_width = |magnify: bool| -> f64 {
        let (mut runtime, _) = run(&format!(
            "local scene = m.ZoomedScene({{ magnify_strokes = {magnify} }})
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
fn removing_animations_draw_until_they_end() {
    // FadeOut and ReplacementTransform take their mobject out of the scene
    // when they end, not when they start.
    let (mut runtime, _) = run(r#"
        local scene = m.Scene()
        local c = m.Circle()
        scene:add(c)
        scene:play(m.FadeOut(c))
        scene:wait()
        scene:play(m.ReplacementTransform(m.Square():shift(m.LEFT * 3), m.Circle():shift(m.RIGHT * 3)))
        scene:wait()
        scene:install()
    "#);
    let mut count = |t: f64| runtime.frame(t).unwrap().drawing.positions.len();
    let (fading, gone) = (count(0.5), count(1.5));
    assert!(fading > gone, "{fading} {gone}");
    // Early in the transform only the morph is drawn, still near the
    // square on the left, not the circle it becomes on the right.
    let hi_x = runtime
        .frame(2.1)
        .unwrap()
        .drawing
        .positions
        .iter()
        .map(|p| p[0])
        .fold(f32::MIN, f32::max);
    assert!(hi_x < 0.0, "{hi_x}");
}

#[test]
fn there_and_back_updates_end_where_they_started() {
    let (_, logs) = run(r#"
        local scene = m.Scene()
        local dot = m.Dot(m.ORIGIN)
        scene:add(dot)
        scene:play(m.UpdateFromAlphaFunc(dot, function(d, a) d:move_to(m.RIGHT * 3 * a) end,
          { rate_func = m.there_and_back, run_time = 2 }))
        print(dot:get_center()[1])
        scene:play(m.UpdateFromAlphaFunc(dot, function(d, a) d:move_to(m.RIGHT * 2 * a) end))
        print(dot:get_center()[1])
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "0");
    assert_eq!(logs[1], "2");
}
