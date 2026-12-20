//! Speech bubbles: lone pi creatures saying things, PiCreatureScene's
//! staging, bubbles replacing each other, and prop stand-ins.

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
fn lone_creatures_say_things_and_images_are_cards() {
    let (_, logs) = run(r#"
        local scene = m.ZoomedScene()
        local morty = m.Mortimer():to_corner(m.DL)
        scene:add(morty)
        scene:play(m.PiCreatureSays(morty, 'Try $x = 1$', { target_mode = 'hooray' }))
        print(morty.bubble ~= nil, morty.mode, scene:duration())
        scene:play(m.RemovePiCreatureBubble(morty, { target_mode = 'pondering', look_at = m.UR }))
        print(morty.bubble == nil, morty.mode, scene:duration())
        local card = m.ImageMobject('Johann_Bernoulli2', { height = 3 })
        print(string.format('%.2f %.2f', card:get_height(), card:get_width()), card.label:get_width() < card.frame:get_width())
        scene:activate_zooming()
        local n = #scene.mobjects
        scene:deactivate_zooming()
        print(n - #scene.mobjects, scene.zoom_activated)
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "true\thooray\t1.5");
    assert_eq!(logs[1], "true\tpondering\t2.5");
    assert_eq!(logs[2], "3.00 2.40\ttrue");
    assert_eq!(logs[3], "2\tfalse");
}

#[test]
fn a_new_bubble_takes_the_others_away() {
    // As manim's introduce_bubble: the teacher speaking ends the student's bubble.
    let (_, logs) = run(r#"
        local scene = m.Scene()
        local staging = m.TeacherStudents(scene)
        local student = staging:get_students()[2]
        staging:student_says('Why?')
        staging:teacher_says('Because.')
        print(staging.bubbles[student] == nil, staging.bubbles[staging:get_teacher()] ~= nil, scene:duration())
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "true\ttrue\t3");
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
fn laptop_and_lone_creature_bubbles() {
    let (_, logs) = run(r#"
        local scene = m.Scene()
        local laptop = m.Laptop({ width = 2 })
        print(laptop.screen ~= nil, laptop:get_width() > 2)
        local morty = m.Mortimer()
        scene:add(morty)
        local says = m.PiCreatureSays(morty, 'Hello')
        scene:play(says)
        print(morty.bubble ~= nil, scene:duration())
        scene:play(m.RemovePiCreatureBubble(morty))
        print(morty.bubble == nil, scene:duration())
        scene:install()
    "#);
    assert_eq!(logs[0], "true\ttrue");
    assert_eq!(logs[1], "true\t1.5");
    assert_eq!(logs[2], "true\t2.5");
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
fn bubble_content_sits_in_the_ellipse_not_the_tail() {
    let (_, logs) = run(r#"
        for _, dir in ipairs({ m.LEFT, m.RIGHT }) do
          local b = m.SpeechBubble(m.Rectangle({ width = 3, height = 1.2 }), { direction = dir, at = { 1, -2, 0 } })
          local s, c = b.shape, b.content
          -- The box's centre sits low (the tail hangs below the ellipse); the
          -- content is centred on the ellipse, a little up.
          print(string.format('%.2f', math.abs(c:get_center()[1] - s:get_center()[1])),
            c:get_center()[2] > s:get_center()[2] + 0.3, c:get_top()[2] < s:get_top()[2] - 0.2)
        end
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "0.00\ttrue\ttrue");
    assert_eq!(logs[1], "0.00\ttrue\ttrue");
}
