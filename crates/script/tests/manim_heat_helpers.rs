//! Heat-video helpers: temperature_to_color, ShowIncreasingSubsets,
//! DashedVMobject, ShowCreationThenFadeAround, frame_time, and billboard
//! text lifted off coplanar fills in a ThreeDScene.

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

fn drawn(runtime: &mut Runtime, t: f64) -> usize {
    runtime.frame(t).unwrap().drawing.positions.len()
}

#[test]
fn temperature_colors_run_blue_to_red() {
    let (_, logs) = run(r#"
        print(m.temperature_to_color(-1), m.temperature_to_color(1), m.temperature_to_color(5))
        print(m.temperature_to_color(0) == m.interpolate_color(m.GREEN, m.GREEN, 0))
        print(m.temperature_to_color(50, 0, 100) == m.temperature_to_color(0))
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "5817565\t16711680\t16711680");
    assert_eq!(logs[1], "true");
    assert_eq!(logs[2], "true");
}

#[test]
fn increasing_subsets_show_more_over_time() {
    let (mut runtime, logs) = run(r#"
        local scene = m.Scene()
        local g = m.VGroup()
        for i = 1, 4 do g:add(m.Square():shift({ 2 * i - 5, 0, 0 })) end
        scene:play(m.ShowIncreasingSubsets(g, { run_time = 4, rate_func = m.linear, int_func = math.ceil }))
        print(scene:duration(), #scene.mobjects)
        scene:wait()
        scene:install()
    "#);
    assert_eq!(logs[0], "4\t1");
    let one = drawn(&mut runtime, 0.5);
    let three = drawn(&mut runtime, 2.5);
    let all = drawn(&mut runtime, 4.5);
    assert!(one > 0 && three > one && all > three, "{one} {three} {all}");
}

#[test]
fn dashed_copies_and_fade_around() {
    let (mut runtime, logs) = run(r#"
        local scene = m.Scene()
        local graph = m.FunctionGraph(function(x) return 0 end, { x_range = { 0, 3 } })
        local dashed = m.DashedVMobject(graph, { num_dashes = 10 })
        print(string.format('%.2f', dashed:family_leaves()[1].dash_length), graph:family_leaves()[1].dash_length)
        scene:add(dashed)
        local sq = m.Square()
        scene:add(sq)
        scene:play(m.ShowCreationThenFadeAround(sq))
        print(scene:duration(), #scene.mobjects)
        scene:install()
    "#);
    assert_eq!(logs[0], "0.15\tnil");
    assert_eq!(logs[1], "2\t2");
    assert!(drawn(&mut runtime, 1.0) > drawn(&mut runtime, 2.0));
}

#[test]
fn frame_time_follows_the_drawn_frame() {
    let (mut runtime, logs) = run(r#"
        local scene = m.Scene()
        print(m.frame_time(-1))
        local dot = m.always_redraw(function()
            return m.Dot({ m.frame_time(0), 0, 0 })
        end)
        scene:add(dot)
        scene:wait(4)
        print(scene:evaluate(2.5, function() return m.frame_time() end))
        scene:install()
    "#);
    assert_eq!(logs[0], "-1");
    assert_eq!(logs[1], "2.5");
    let x1 = runtime.frame(1.0).unwrap().drawing.positions[0][0];
    let x3 = runtime.frame(3.0).unwrap().drawing.positions[0][0];
    assert!(x3 > x1, "{x1} {x3}");
}

#[test]
fn billboard_text_lifts_towards_the_eye() {
    let (_, logs) = run(r#"
        local scene = m.ThreeDScene()
        scene:set_camera_orientation({ phi = 0, theta = -90 * m.DEGREES })
        scene:add(m.Rectangle({ fill_opacity = 1 }), m.Tex('x'))
        scene:wait()
        local zs = {}
        local fake = setmetatable({}, { __index = function(_, k)
            if k == 'text' then return function(_, x, y, z) zs[#zs + 1] = z end end
            return function() end
        end })
        scene:draw(fake, 0.5)
        print(#zs, zs[1] > 0.01, zs[1] < 0.05)
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "1\ttrue\ttrue");
}
