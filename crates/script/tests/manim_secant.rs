//! GraphScene's secant slope groups (labels, sliding along the graph) and
//! PiCreatureScene's single-creature staging.

use pipeline_script::Runtime;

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
fn secant_groups_label_their_legs_and_slide() {
    let (mut runtime, logs) = run(r#"
        local scene = m.Scene()
        local axes = m.GraphAxes({ x_min = -1, x_max = 4, y_min = -1, y_max = 10 })
        local graph = axes:get_graph(function(x) return x * x end)
        local ss = axes:get_secant_slope_group(1, graph, { dx = 1, dx_label = 'dx', df_label = 'df' })
        print(ss.dx_label ~= nil, ss.df_label ~= nil, ss.dx_label:get_center()[2] < ss.dx_line:get_center()[2])
        local before = #ss:family_leaves()
        scene:add(ss)
        scene:play(m.SecantSlopeGroupChange(ss, { target_x = 2, target_dx = 0.5, run_time = 2 }))
        local corner = axes:c2p(2.5, 4)
        local d = ss.dx_line:get_end() - corner
        print(#ss:family_leaves() == before, string.format('%.3f', math.abs(d[1]) + math.abs(d[2])))
        print(ss.dx_label:get_width() <= 0.8 * ss.dx_line:get_width() + 1e-9)
        local plain = axes:get_secant_slope_group(0, graph, { include_secant_line = false })
        print(plain:len())
        scene:install()
    "#);
    assert_eq!(logs[0], "true\ttrue\ttrue");
    assert_eq!(logs[1], "true\t0.000");
    assert_eq!(logs[2], "true");
    assert_eq!(logs[3], "2");
    assert!(runtime.frame(1.0).is_ok());
}

#[test]
fn a_pi_creature_scene_says_thinks_and_changes_mode() {
    let (_, logs) = run(r#"
        local scene = m.Scene()
        local s = m.PiCreatureScene(scene)
        scene:add(s.pi_creature)
        print(s.pi_creature:get_center()[1] > 0)
        s:say('Hi')
        local t0 = scene.time
        s:change_mode('happy')
        print(scene.time - t0, s.pi_creature.mode)
        s:remove_bubble()
        print(s.bubble == nil)
        local r = m.PiCreatureScene(scene, { use_morty = false })
        print(r.pi_creature:get_center()[1] < 0)
        r:think('...')
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "true");
    assert_eq!(logs[1], "1\thappy");
    assert_eq!(logs[2], "true");
    assert_eq!(logs[3], "true");
}

#[test]
fn running_start_pulls_back_then_arrives() {
    let (_, logs) = run(r#"
        print(m.running_start(0), m.running_start(1), m.running_start(0.2) < 0)
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "0\t1\ttrue");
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
