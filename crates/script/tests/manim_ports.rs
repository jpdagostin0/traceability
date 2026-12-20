//! Ports of 3Blue1Brown's scene helpers: GraphScene axes, graph labels,
//! Riemann rectangles, ApplyWave, tips, and the pi creature stand-ins.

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

fn f(s: &str) -> f64 {
    s.parse().unwrap_or_else(|_| panic!("{s}"))
}

#[test]
fn graph_axes_follow_a_graphscene_config() {
    let (_, logs) = run(r#"
        local axes = m.GraphAxes({ x_min = 0, x_max = 4, x_axis_width = 7, y_min = 0, y_max = 20,
          y_tick_frequency = 2.5, x_labeled_nums = { 0, 1, 2, 3, 4 }, exclude_zero_label = false,
          graph_origin = m.vec(-3.25, -2.5, 0), x_axis_label = '$r$', y_axis_label = '' })
        local o, x1 = axes:c2p(0, 0), axes:c2p(4, 0)
        print(o[1], o[2], x1[1] - o[1], axes:c2p(0, 20)[2] - o[2])
        print(axes.x_axis.numbers:len(), axes.y_axis_label_mob == nil, axes.x_axis_label_mob ~= nil)
        local graph = axes:get_graph(function(r) return 2 * math.pi * r end, { x_range = { 0, 4 } })
        local rects = axes:get_riemann_rectangles(graph, { x_min = 0, x_max = 3, dx = 0.1,
          start_color = m.BLUE, end_color = m.GREEN })
        print(rects:len())
        local label = axes:get_graph_label(graph, '2\\pi r', { x_val = 2.5, direction = m.UL })
        print(label:get_center()[1] < axes:i2gp(2.5, graph)[1])
        local d = axes:get_derivative_graph(axes:get_graph(function(x) return x * x end, { x_range = { 0, 3 } }))
        print(string.format('%.4f', d.underlying_function(1.5)))
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "-3.25\t-2.5\t7\t6");
    assert_eq!(logs[1], "5\ttrue\ttrue");
    assert_eq!(logs[2], "30");
    assert_eq!(logs[3], "true");
    assert_eq!(logs[4], "3.0000");
}

#[test]
fn apply_wave_returns_and_tips_point_along_the_path() {
    let (mut runtime, logs) = run(r#"
        local scene = m.Scene()
        local line = m.Line(m.vec(-2, 0, 0), m.vec(2, 0, 0))
        scene:add(line)
        scene:play(m.ApplyWave(line, { amplitude = 0.5, run_time = 2 }))
        print(line:get_center()[2])
        local arc = m.Arc({ radius = 1, angle = math.pi / 2 }):add_tip()
        local tip = arc.tip:get_center()
        print(arc:len(), tip[1] < 0.3 and tip[2] > 0.6)
        scene:install()
    "#);
    assert_eq!(logs[0], "0");
    assert_eq!(logs[1], "1\ttrue");
    // Mid-wave the line is lifted somewhere.
    let frame = runtime.frame(1.0).unwrap();
    let top = frame
        .drawing
        .positions
        .iter()
        .map(|p| p[1])
        .fold(f32::MIN, f32::max);
    assert!(top > 0.1, "{top}");
}

#[test]
fn creatures_look_blink_and_talk() {
    let (mut runtime, logs) = run(r#"
        local scene = m.Scene()
        local staging = m.TeacherStudents(scene)
        staging:enter()
        local teacher = staging:get_teacher()
        local before = teacher.pupils:get_center()
        staging:look_at(m.vec(7, 4, 0))
        local after = teacher.pupils:get_center()
        print(after[2] > before[2])
        local bubble = staging:teacher_says('Hello')
        print(bubble.content.tex_string, bubble:get_center()[2] > teacher:get_center()[2])
        scene:play(m.Blink(teacher))
        print(string.format('%.6f', teacher.eyes:get_height() - teacher.eyes[1]:get_height()))
        staging:remove_bubbles()
        staging:exit()
        local series = m.VideoSeries()
        print(series:len(), series:get_width() <= m.FRAME_WIDTH - 0.99)
        local car = m.Car()
        scene:play(m.MoveCar(car, m.vec(3, 1, 0)))
        print(car:get_center()[1])
        m.play_opening_quote(scene, { quote = { 'The art of doing mathematics is finding that', 'special case' },
          highlighted_quote_terms = { ['special case'] = m.BLUE }, author = 'David Hilbert' })
        print(scene:duration() > 10)
        scene:install()
    "#);
    assert_eq!(logs[0], "true");
    assert_eq!(logs[1], "Hello\ttrue");
    assert!(f(&logs[2]).abs() < 1e-9, "the eyes open again: {}", logs[2]);
    assert_eq!(logs[3], "11\ttrue");
    assert_eq!(logs[4], "3");
    assert_eq!(logs[5], "true");
    for t in [0.0, 2.0, 5.0, 12.0] {
        runtime.frame(t).unwrap();
    }
}

#[test]
fn there_and_back_leaves_the_mobject_as_it_was() {
    let (_, logs) = run(r#"
        local scene = m.Scene()
        local sq = m.Square()
        scene:add(sq)
        scene:play(sq:animate({ rate_func = m.squish_rate_func(m.there_and_back, 0.2, 0.6) }):shift(m.RIGHT * 3))
        scene:play(sq:animate():shift(m.UP))
        print(sq:get_center()[1], sq:get_center()[2])
        scene:install()
    "#);
    assert_eq!(logs[0], "0\t1");
}

#[test]
fn become_takes_the_other_shape_at_once() {
    let (_, logs) = run(r#"
        local label = m.Tex('R')
        label:become(m.Tex('3'):shift(m.RIGHT))
        print(label.text, label:get_center()[1])
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "$\\displaystyle 3$\t1");
}

#[test]
fn regular_polygons_take_manim_keywords_and_fill() {
    let (_, logs) = run(r#"
        local t = m.RegularPolygon({ n = 3, start_angle = math.pi / 2, fill_color = m.WHITE, fill_opacity = 1, stroke_width = 0 })
        print(#t.points / 3, t.fill_opacity, t.stroke_width)
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "3\t1\t0");
}

#[test]
fn sections_while_skipping_are_dropped() {
    let (_, logs) = run(r#"
        local scene = m.Scene()
        scene:section('a', { source = 0 })
        scene:wait(2)
        scene:force_skipping()
        scene:section('replayed', { source = 100 })
        scene:revert_to_original_skipping_status()
        scene:section('b', { source = 5 })
        print(#scene.sections, scene.sections[2].name, scene:duration())
        scene:install()
    "#);
    assert_eq!(logs[0], "2\tb\t5");
}

#[test]
fn updaters_end_where_the_rate_function_ends() {
    let (_, logs) = run(r#"
        local scene = m.Scene()
        local dot = m.Dot(m.ORIGIN)
        scene:add(dot)
        scene:play(m.UpdateFromAlphaFunc(dot, function(d, a) d:move_to(m.RIGHT * (2 * a)) end,
          { rate_func = m.there_and_back }))
        print(dot:get_center()[1])
        scene:play(m.UpdateFromAlphaFunc(dot, function(d, a) d:move_to(m.RIGHT * (2 * a)) end))
        print(dot:get_center()[1])
        scene:install()
    "#);
    assert_eq!(logs[0], "0");
    assert_eq!(logs[1], "2");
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
