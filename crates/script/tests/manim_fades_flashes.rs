//! Opacity fades (VFadeIn, VFadeInThenOut), FlashAround/FlashUnder,
//! ShowCreationThenFadeOut, Cross, FullScreenFadeRectangle and match_x/y.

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
fn v_fade_in_then_out_ends_removed() {
    let (mut runtime, logs) = run(r#"
        local scene = m.Scene()
        local sq = m.Square()
        scene:play(m.VFadeInThenOut(sq, { run_time = 2 }))
        print(scene:duration(), #scene.mobjects)
        scene:wait()
        scene:install()
    "#);
    assert_eq!(logs[0], "2\t0");
    assert!(drawn(&mut runtime, 1.0) > 0);
    assert_eq!(drawn(&mut runtime, 2.5), 0);
}

#[test]
fn flashes_leave_nothing_behind() {
    let (mut runtime, logs) = run(r#"
        local scene = m.Scene()
        local sq = m.Square()
        scene:add(sq)
        scene:play(m.FlashAround(sq))
        scene:play(m.FlashUnder(sq))
        scene:play(m.ShowCreationThenFadeOut(m.Circle()))
        print(scene:duration(), #scene.mobjects)
        scene:install()
    "#);
    assert_eq!(logs[0], "4\t1");
    let base = drawn(&mut runtime, 4.0);
    assert!(drawn(&mut runtime, 0.5) > base);
    assert!(drawn(&mut runtime, 1.5) > base);
    assert!(drawn(&mut runtime, 2.9) > base);
}

#[test]
fn cross_and_fade_rectangle_cover_their_targets() {
    let (_, logs) = run(r#"
        local sq = m.Square({ side_length = 2 })
        local cross = m.Cross(sq, { stroke_width = { 2, 5, 5, 2 } })
        print(#cross.submobjects, cross[1].stroke_width, string.format('%.1f', cross:get_width()))
        local veil = m.FullScreenFadeRectangle()
        print(veil:get_width() > 3 * 14, veil[1] == nil and veil.fill_opacity or veil:family_leaves()[1].fill_opacity)
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "2\t5\t2.0");
    assert_eq!(logs[1], "true\t0.7");
}

#[test]
fn match_x_and_y_line_up_centres() {
    let (_, logs) = run(r#"
        local a = m.Square():shift({ 2, 3, 0 })
        local b = m.Circle():match_x(a)
        local c = m.Circle():match_y({ 0, -1, 0 }):match_color(m.Dot(m.ORIGIN, { color = m.RED }))
        print(b:get_x(), b:get_y(), c:get_y(), c:family_leaves()[1].stroke_color[1])
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "2\t0\t-1\t0.9882352941176471");
}
