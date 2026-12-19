//! The eola port helpers: VectorScene and LinearTransformationScene set up
//! on an existing scene (vector_scene.lua, linear_transformation.lua).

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
fn transposed_matrix_moves_vectors_labels_and_plane() {
    let logs = run(r#"
        local scene = m.Scene()
        local lt = m.linear_transformation_scene(scene)
        local v = lt:add_vector({ -1, 2 })
        local label = lt:add_transformable_label(lt.i_hat, '\\hat{\\imath}', { new_label = 'L(\\hat{\\imath})' })
        local dot = m.Dot(m.RIGHT)
        lt:add_moving_mobject(dot)
        local before = scene:duration()
        lt:apply_transposed_matrix({ { 1, -2 }, { 3, 0 } })
        local function p(x) return string.format('%.2f', x) end
        print(p(scene:duration() - before))
        local e = v:get_end()
        print(p(e[1]), p(e[2]))
        local i = lt.i_hat:get_end()
        print(p(i[1]), p(i[2]))
        local lc = label:get_center()
        -- Left of the moved i-hat (pointing down-right): up and to the right of its middle.
        print(lc[1] > 0.5 and lc[2] > -1 and math.abs((lc[2] + 1) / (lc[1] - 0.5) - 0.5) < 0.01, p(dot:get_center()[1]), p(dot:get_center()[2]))
        print(lt.frame_width ~= nil, #lt.moving_vectors)
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "3.00");
    assert_eq!(logs[1], "5.00\t2.00");
    assert_eq!(logs[2], "1.00\t-2.00");
    assert_eq!(logs[3], "true\t1.00\t-2.00");
    assert_eq!(logs[4], "true\t3");
}

#[test]
fn coordinate_labels_and_vector_labels() {
    let logs = run(r#"
        local scene = m.Scene()
        local vs = m.vector_scene(scene)
        local v = m.Vector({ 3, -2 })
        local label = m.vector_coordinate_label(v, { color = m.GREEN })
        local entries = label:get_mob_matrix()
        print(entries[1][1].text, entries[2][1].text, label:get_left()[1] > 3)
        local w = m.Vector({ -2, 1 })
        print(m.vector_coordinate_label(w):get_right()[1] < -2)
        local l = vs:get_vector_label(m.Vector({ 2, 0 }), 'v', { direction = 'right' })
        local c = l:get_center()
        print(string.format('%.1f', c[1]), c[2] < 0)
        local f = m.linear_transformation_scene(scene):get_matrix_transformation({ { 0, -1 }, { 1, 0 } })
        local q = f({ 1, 0, 0 })
        print(string.format('%.0f %.0f', q[1], q[2]))
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "$3$\t$-2$\ttrue");
    assert_eq!(logs[1], "true");
    assert_eq!(logs[2], "1.0\ttrue");
    assert_eq!(logs[3], "0 1");
}

#[test]
fn set_color_keeps_background_rectangles_black() {
    let logs = run(r#"
        local matrix = m.Matrix({ { 1, 2 }, { 3, 4 } })
        matrix:add_background_to_entries()
        matrix:get_columns()[1]:set_color(m.GREEN)
        local entry = matrix:get_mob_matrix()[1][1]
        local back = entry.background_rectangle
        local text
        for _, leaf in ipairs(entry:family_leaves()) do if leaf ~= back then text = leaf end end
        print(back:get_color() == m.BLACK, text:get_color() ~= back:get_color())
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "true\ttrue");
}
