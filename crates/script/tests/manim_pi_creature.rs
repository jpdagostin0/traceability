//! Pi creatures: drawn moods, eyes that look and blink like manim's
//! PiCreature, copies that own their parts, and the teacher-and-students
//! staging placed as in TeacherStudentsScene.

use pipeline_script::Runtime;

/// Loads `body` (with `m` the manim module) and returns what it printed.
fn run(body: &str) -> Vec<String> {
    let mut runtime = Runtime::new();
    let source = format!("local m = require 'manim'\n{body}");
    runtime
        .load(&source)
        .unwrap_or_else(|e| panic!("{e}\n{source}"));
    runtime.take_logs()
}

#[test]
fn a_creature_has_a_body_mouth_and_eyes_resting_on_the_bar() {
    let logs = run(r#"
        local r = m.Randolph()
        print(string.format('%.3f', r:get_height()), #r:family_leaves())
        -- Eyes sit on the body's top (the bar), flat-bottomed.
        local body_top, eyes_bottom = r.body:get_top()[2], r.eyes:get_bottom()[2]
        print(string.format('%.3f', math.abs(body_top - eyes_bottom)))
        -- The mouth is on the bar, between the eyes.
        local mouth = r.mouth:get_center()
        print(mouth[2] < body_top, mouth[2] > body_top - 0.4, mouth[1] > r.eyes[1]:get_left()[1])
        -- Pupils are 0.4 of the eye's radius.
        print(string.format('%.2f', r.eyes[1].pupil:get_width() / r.eyes[1].iris:get_width()))
        -- set_color colours the body only.
        r:set_color(m.RED)
        print(r.body:get_color() == m.RED, r.eyes[1].iris:get_color() == m.WHITE, r:get_color() == m.RED)
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "3.000\t8");
    assert!(logs[1].parse::<f64>().unwrap() < 0.01, "{}", logs[1]);
    assert_eq!(logs[2], "true\ttrue\ttrue");
    assert_eq!(logs[3], "0.40");
    assert_eq!(logs[4], "true\ttrue\ttrue");
}

#[test]
fn moods_change_the_pose_and_keep_the_eyes_in_place() {
    let logs = run(r#"
        local r = m.Randolph():shift(m.vec(2, -1, 0)):scale(0.5)
        local eyes = r.eyes[1].iris:get_bottom()
        local width = r.eyes[2].iris:get_right()[1] - r.eyes[1].iris:get_left()[1]
        local plain_top = r.body:get_top()[2]
        r:change_mode('hooray')
        -- Raised arms reach above the bar; the eyes do not move or resize.
        print(r.body:get_top()[2] > plain_top + 0.1, r.mode)
        local now = r.eyes[2].iris:get_right()[1] - r.eyes[1].iris:get_left()[1]
        print(string.format('%.4f %.4f %.4f', (r.eyes[1].iris:get_bottom() - eyes)[1], (r.eyes[1].iris:get_bottom() - eyes)[2], now - width))
        -- Lids: a pondering eye is shorter than a plain one.
        local open = r.eyes[1].iris:get_height()
        r:change_mode('pondering')
        print(r.eyes[1].iris:get_height() < open * 0.9)
        -- Unknown moods draw the plain pose.
        r:change_mode('no_such_mood')
        print(string.format('%.3f', r.body:get_top()[2] - plain_top))
        -- Mortimer faces left: mirrored pose.
        local morty = m.Mortimer()
        print(morty:is_flipped(), m.Randolph():is_flipped())
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "true\thooray");
    assert_eq!(logs[1], "0.0000 0.0000 0.0000");
    assert_eq!(logs[2], "true");
    assert_eq!(logs[3], "0.000");
    assert_eq!(logs[4], "true\tfalse");
}

#[test]
fn pupils_look_to_the_rim_and_level() {
    let logs = run(r#"
        local r = m.Randolph()
        r:look_at(m.vec(0, 10, 0))
        local up = r.eyes[1].pupil:get_center()[2] - r.eyes[1].iris:get_center()[2]
        r:look(m.LEFT)
        local eye = r.eyes[1]
        local dx = eye.pupil:get_center()[1] - eye.iris:get_center()[1]
        -- manim: the pupil's centre goes to the rim less 0.75 of its radius.
        local expect = eye.iris:get_width() / 2 - 0.75 * eye.pupil:get_width() / 2
        print(up > 0, string.format('%.4f', dx + expect))
        print(string.format('%.6f', r.eyes[1].pupil:get_bottom()[2] - r.eyes[2].pupil:get_bottom()[2]))
        -- A copy looks on its own; the original's pupils stay.
        local before = r.pupils:get_center()
        local c = r:copy()
        c:look(m.RIGHT)
        print(string.format('%.6f', (r.pupils:get_center() - before)[1]), c.pupils:get_center()[1] > before[1])
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "true\t0.0000");
    assert_eq!(logs[1], "0.000000");
    assert_eq!(logs[2], "0.000000\ttrue");
}

#[test]
fn animated_moods_and_looks_land_on_the_creature() {
    let logs = run(r#"
        local scene = m.Scene()
        local r = m.Randolph()
        scene:add(r)
        local y = r.pupils:get_center()[2]
        scene:play(r:animate():change_mode('confused'):look_at(m.vec(0, -10, 0)))
        print(r.mode, r.pupils:get_center()[2] < y)
        scene:play(m.ApplyMethod(r, function(c) c:change_mode('happy') end))
        print(r.mode)
        -- Blink closes the eyes onto their bottom and opens them again.
        local h = r.eyes:get_height()
        scene:play(m.Blink(r))
        print(string.format('%.6f', r.eyes:get_height() - h), scene:duration())
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "confused\ttrue");
    assert_eq!(logs[1], "happy");
    assert_eq!(logs[2], "0.000000\t2.4");
}

#[test]
fn the_staging_is_placed_like_teacher_students_scene() {
    let logs = run(r#"
        local scene = m.Scene()
        local s = m.TeacherStudents(scene)
        local teacher, students = s:get_teacher(), s:get_students()
        print(string.format('%.2f %.2f', teacher:get_height(), students[1]:get_height()))
        -- 0.25 from the corners, as measured on the videos.
        print(string.format('%.2f %.2f %.2f', teacher:get_right()[1], teacher:get_bottom()[2], students[1]:get_left()[1]))
        print(teacher:is_flipped(), students[1]:get_color() == m.BLUE_D, students[2]:get_color() == m.BLUE_C,
          students[3]:get_color() == m.BLUE_E, teacher:get_color() == m.GREY_BROWN)
        -- Students look at the teacher, the teacher at the last student.
        print(students[1]:get_looking_direction()[1] > 0, teacher:get_looking_direction()[1] < 0)
        s:play_student_changes({ 'pondering', nil, 'erm' })
        print(students[1].mode, students[2].mode, students[3].mode, scene:duration())
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "2.80 2.24");
    assert_eq!(logs[1], "6.86 -3.75 -6.86");
    assert_eq!(logs[2], "true\ttrue\ttrue\ttrue\ttrue");
    assert_eq!(logs[3], "true\ttrue");
    assert_eq!(logs[4], "pondering\tplain\term\t1");
}

#[test]
fn a_creature_faded_to_zero_comes_back_whole() {
    let logs = run(r#"
        local scene = m.Scene()
        local r = m.Randolph()
        scene:add(r)
        scene:play(m.ApplyMethod(r, function(c) c:set_opacity(0) end))
        scene:play(m.ApplyMethod(r, function(c) c:set_opacity(1) end))
        local shown = 0
        for _, leaf in ipairs(r:family_leaves()) do
          if leaf.fill_opacity == 1 then shown = shown + 1 end
        end
        print(shown, #r:family_leaves())
        -- Video icons are outlines with a filled play triangle, as in 3b1b's.
        local icon = m.VideoIcon()
        print(icon[1].fill_opacity, icon[2].fill_opacity, m.Car():get_color() == m.GREY_B)
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "8\t8");
    assert_eq!(logs[1], "0\t1\ttrue");
}

#[test]
fn every_mood_body_is_a_simple_outline() {
    // A self-crossing outline fills with holes: bent arms showed blobs and
    // loops by the face (hand-to-chin moods).
    let logs = run(r#"
        local bad = {}
        local names = {}
        for name in pairs(require('manim.shared').I.PI_CREATURE_MODES) do names[#names + 1] = name end
        table.sort(names)
        local function cross(a, b, c, d)
          local function o(p, q, r) return (q[1] - p[1]) * (r[2] - p[2]) - (q[2] - p[2]) * (r[1] - p[1]) end
          return o(a, b, c) * o(a, b, d) < 0 and o(c, d, a) * o(c, d, b) < 0
        end
        for _, name in ipairs(names) do
          local r = m.Randolph({ mode = name })
          for _, leaf in ipairs({ r.body, r.mouth }) do
            local p, pts = leaf.points, {}
            for i = 1, #p, 3 do pts[#pts + 1] = { p[i], p[i + 1] } end
            local n, hit = #pts, false
            for i = 1, n do
              for j = i + 2, n do
                if not (i == 1 and j == n) and cross(pts[i], pts[i % n + 1], pts[j], pts[j % n + 1]) then hit = true end
              end
            end
            if hit then bad[#bad + 1] = name end
          end
        end
        print(#names, table.concat(bad, ','))
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "26\t");
}
