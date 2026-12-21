//! What differs between the manim versions the videos were made with, as the
//! port reproduces it: `Tex` in display style (every version's `align*`),
//! matrix numbers as numpy's `str()` printed them, TeacherStudentsScene's
//! grey frame since 2020, text transforms that show one formula at a time,
//! framed screens with something in them, and pre-2019 yellow arrows.

use pipeline_script::Runtime;

/// The lines `body` prints, run after `local m = require 'manim'`.
fn run(body: &str) -> Vec<String> {
    let mut runtime = Runtime::new();
    let source = format!("local m = require 'manim'\n{body}\nfunction pipeline.draw() end");
    runtime
        .load(&source)
        .unwrap_or_else(|e| panic!("{e}\n{source}"));
    runtime.take_logs()
}

#[test]
fn tex_is_display_style_and_text_math_inline() {
    let logs = run(r#"
        local function shown(mob)
          local leaf = mob.text and mob or mob[1]
          return tostring(leaf.text:find('\\displaystyle', 1, true) ~= nil)
        end
        print(shown(m.Tex('{dA \\over dx}')), shown(m.Tex('{dA', '\\over', 'dx}')),
          shown(m.Tex('x', { display = false })), shown(m.TexText('$\\frac{1}{2}$ of it')),
          shown(m.TexText('Half', '$\\frac{1}{2}$')))
        m.config.tex_display = false
        print(shown(m.Tex('{dA \\over dx}')), shown(m.Tex('{dA \\over dx}', { display = true })))
    "#);
    assert_eq!(logs, ["true\ttrue\tfalse\tfalse\tfalse", "false\ttrue"]);
}

#[test]
fn numbers_print_as_python_str() {
    let logs = run(r#"
        print(m.py_str(0.5), m.py_str(-3), m.py_str(-3, true), m.py_str(1 / 3), m.py_str(0.1 + 0.2),
          m.py_str(-0.0), m.py_str(1e-5))
    "#);
    assert_eq!(logs, ["0.5\t-3\t-3.0\t0.333333333333\t0.3\t0\t1e-05"]);
}

#[test]
fn a_matrix_with_a_decimal_prints_every_entry_as_a_float() {
    let logs = run(r#"
        local function entries(mx)
          local out = {}
          for _, e in ipairs(mx:get_entries().submobjects) do out[#out + 1] = e.tex_string end
          return table.concat(out, ' ')
        end
        print(entries(m.Matrix({ { 0, -1.5 }, { 2, 1 } })))
        print(entries(m.Matrix({ { 0, -1 }, { 2, 1 } })))
        print(entries(m.Matrix({ { 0.5, 1 } }, { numpy_floats = false })))
        print(entries(m.Matrix({ '1/3', 2.5 })))
        print(m.get_det_text(m.Matrix({ { 1, 0 }, { 0, 1 } }), 0.5).result.tex_string)
    "#);
    assert_eq!(logs, ["0.0 -1.5 2.0 1.0", "0 -1 2 1", "0.5 1", "1/3 2.5", "0.5"]);
}

#[test]
fn teacher_students_frame_is_grey_when_configured() {
    let logs = run(r#"
        local scene = m.Scene()
        local plain = m.TeacherStudents(scene)
        print(tostring(plain.background), #scene.mobjects)
        m.config.teacher_students_background = m.GREY_E
        local bob = m.Dot()
        scene:add(bob)
        local grey = m.TeacherStudents(scene)
        print(scene.mobjects[1] == grey.background, scene.mobjects[2] == bob,
          string.format('%.3f', grey.background.fill_color[1]), grey.background:get_width() > m.FRAME_WIDTH)
        local black = m.TeacherStudents(m.Scene(), { background_color = false })
        print(tostring(black.background))
    "#);
    assert_eq!(logs, ["nil\t0", "true\ttrue\t0.133\ttrue", "nil"]);
}

#[test]
fn a_text_transform_shows_one_text_at_a_time() {
    let logs = run(r#"
        local scene = m.Scene()
        local a = m.Tex('A')
        scene:add(a)
        local anim = m.Transform(a, m.Tex('B'):shift(m.RIGHT))
        anim:_begin(scene)
        local function opacities(alpha)
          local out = {}
          for _, s in ipairs(anim:_states(alpha)) do out[#out + 1] = string.format('%.2f', s.fill_opacity) end
          return table.concat(out, ' ')
        end
        print(opacities(0.1), opacities(0.5), opacities(0.9))
    "#);
    // Old text alone early on, the new alone late, half and half mid-way.
    assert_eq!(logs, ["1.00 0.00\t0.50 0.50\t0.00 1.00"]);
}

#[test]
fn a_screen_holds_its_content_or_a_title_card() {
    let logs = run(r#"
        local s = m.Screen({ height = 6, title = 'Chapter 4', subtitle = 'Chain rule intuition' })
        local f, c = s.frame, s.content
        print(string.format('%.3f %.3f', f:get_width(), f:get_height()), string.format('%.3f', f.fill_color[1]),
          #c.submobjects, c:get_width() < f:get_width(), c:get_height() < f:get_height())
        local wide = m.Screen({ content = m.Line(m.LEFT * 20, m.RIGHT * 20), buff = 0.5 }):shift(m.UP)
        print(string.format('%.3f %.3f', wide.content:get_width(), wide.content:get_center()[2]))
        local built = m.Screen({ content = function() return m.Circle({ radius = 1 }) end })
        print(string.format('%.3f', built.content:get_width()))
    "#);
    assert_eq!(
        logs,
        ["10.667 6.000\t0.000\t3\ttrue\ttrue", "6.111 1.000", "2.000"]
    );
}

#[test]
fn arrows_are_yellow_when_configured() {
    let logs = run(r#"
        local function hex(mob) return string.format('%06X', mob:get_color()) end
        print(hex(m.Arrow(m.LEFT, m.RIGHT)), hex(m.Vector(m.RIGHT)))
        m.config.arrow_color = m.YELLOW_C
        print(hex(m.Arrow(m.LEFT, m.RIGHT)), hex(m.Vector(m.RIGHT)), hex(m.Arrow(m.LEFT, m.RIGHT, { color = m.BLUE })))
    "#);
    assert_eq!(logs, ["FFFFFF\tFFFFFF", "FFFF00\tFFFF00\t58C4DD"]);
}
