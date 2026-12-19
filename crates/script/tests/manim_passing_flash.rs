//! Passing flashes (ShowCreationThenDestruction, ShowPassingFlash), Title
//! and the teacher holding things up.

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

/// The x extent of everything drawn at `t`.
fn x_extent(runtime: &mut Runtime, t: f64) -> Option<(f32, f32)> {
    let frame = runtime.frame(t).unwrap();
    let xs: Vec<f32> = frame.drawing.positions.iter().map(|p| p[0]).collect();
    if xs.is_empty() {
        return None;
    }
    let lo = xs.iter().copied().fold(f32::MAX, f32::min);
    let hi = xs.iter().copied().fold(f32::MIN, f32::max);
    Some((lo, hi))
}

#[test]
fn show_creation_then_destruction_draws_then_erases() {
    let (mut runtime, logs) = run(r#"
        local scene = m.Scene()
        local line = m.Line({ -4, 0, 0 }, { 4, 0, 0 })
        scene:play(m.ShowCreationThenDestruction(line))
        print(scene:duration(), #scene.mobjects)
        scene:wait()
        scene:install()
    "#);
    assert_eq!(logs[0], "2\t0");
    // Early on only the start is drawn, late only the end, then nothing.
    let (lo, hi) = x_extent(&mut runtime, 0.5).unwrap();
    assert!(lo < -3.9 && hi < 0.0, "{lo} {hi}");
    let (lo, hi) = x_extent(&mut runtime, 1.6).unwrap();
    assert!(lo > 0.0 && hi > 3.9, "{lo} {hi}");
    assert!(x_extent(&mut runtime, 2.5).is_none());
}

#[test]
fn show_passing_flash_shows_a_short_window() {
    let (mut runtime, _) = run(r#"
        local scene = m.Scene()
        local line = m.Line({ -4, 0, 0 }, { 4, 0, 0 })
        scene:play(m.ShowPassingFlash(line, { time_width = 0.25, rate_func = m.linear }))
        scene:install()
    "#);
    let (lo, hi) = x_extent(&mut runtime, 0.5).unwrap();
    assert!(hi - lo < 2.2 && hi - lo > 1.5, "{lo} {hi}");
}

#[test]
fn titles_sit_at_the_top_with_a_rule() {
    let (_, logs) = run(r#"
        local title = m.Title('Calculus 101')
        local rule = title.underline
        print(title:get_top()[2] > 3.3, string.format('%.2f', rule:get_width()),
          rule:get_y() < title.words:get_bottom()[2])
        local plain = m.Title('Essence', { include_underline = false })
        print(plain.underline == nil, #plain.submobjects)
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "true\t12.22\ttrue");
    assert_eq!(logs[1], "true\t1");
}

#[test]
fn teachers_hold_things_up_over_their_hand() {
    let (_, logs) = run(r#"
        local scene = m.Scene()
        local staging = m.TeacherStudents(scene)
        scene:add(staging:get_pi_creatures())
        local words = m.TexText('Example')
        staging:teacher_holds_up(words)
        local spot = staging:get_hold_up_spot()
        print(math.abs(words:get_bottom()[2] - spot[2]) < 1e-6, staging.teacher.mode, scene:duration())
        print(staging:get_screen():get_left()[1] < -5)
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "true\traise_right_hand\t1");
    assert_eq!(logs[1], "true");
}
