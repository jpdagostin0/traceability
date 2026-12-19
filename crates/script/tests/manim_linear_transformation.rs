//! LinearTransformationScene as staging in a shared scene (the eola ports):
//! transposed matrices with path arcs, labels and coordinates that follow
//! the basis vectors, foreground mobjects and instant jumps.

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
fn staging_moves_basis_vectors_in_a_shared_scene() {
    let logs = run(r#"
        local scene = m.Scene()
        local lt = m.LinearTransformationScene(scene, { foreground_plane_kwargs = { x_radius = 14, secondary_line_ratio = 0 } })
        print(lt.scene == scene, lt.plane ~= nil, #lt.moving_vectors)
        lt:apply_transposed_matrix({ { 0, 1 }, { -1, 0 } })
        local i, j = lt.i_hat:get_end(), lt.j_hat:get_end()
        print(string.format('%.2f %.2f %.2f %.2f %g', i[1], i[2], j[1], j[2], scene:duration()))
        lt:apply_transposed_matrix({ { 1, 0 }, { 1, 1 } }, { run_time = 0 })
        i, j = lt.i_hat:get_end(), lt.j_hat:get_end()
        print(string.format('%.2f %.2f %.2f %.2f %g', i[1], i[2], j[1], j[2], scene:duration()))
        local f = lt:get_matrix_transformation({ { 1, -1 }, { 1, 0 } })
        local p = f(m.vec(2, 3, 0))
        print(p[1], p[2])
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "true\ttrue\t2");
    assert_eq!(logs[1], "0.00 1.00 -1.00 0.00 3");
    assert_eq!(logs[2], "1.00 1.00 -1.00 0.00 3");
    assert_eq!(logs[3], "-1\t2");
}

#[test]
fn rotations_travel_along_arcs() {
    // A quarter turn's path arc keeps i-hat's tip on the unit circle halfway.
    let logs = run(r#"
        local scene = m.Scene()
        local lt = m.LinearTransformationScene(scene)
        lt:apply_transposed_matrix({ { 0, 1 }, { -1, 0 } }, { rate_func = m.linear, run_time = 2 })
        function pipeline.draw() end
        local seg = scene.segments[#scene.segments]
        for _, a in ipairs(seg.animations) do
          if a.mobject == lt.i_hat then
            local s = a:_states(0.5)[1]
            print(string.format('%.2f', math.sqrt(s.points[4] ^ 2 + s.points[5] ^ 2)))
          end
        end
    "#);
    assert_eq!(logs[0], "1.00");
}

#[test]
fn labels_coordinates_and_foreground() {
    let logs = run(r#"
        local scene = m.Scene()
        local lt = m.LinearTransformationScene(scene, { show_basis_vectors = false })
        local v = lt:add_vector({ 1, 0 }, { color = m.X_COLOR })
        local label = lt:add_transformable_label(v, '\\hat{\\imath}', { new_label = '\\hat{\\imath}', color = m.X_COLOR })
        local title = m.TexText('Shear')
        lt:add_foreground_mobject(title)
        lt:apply_transposed_matrix({ { 2, 1 }, { 0, 1 } })
        local e = v:get_end()
        print(e[1], e[2], #lt.transformable_labels, title:family_leaves()[1].z_index)
        local coords = lt:write_vector_coordinates(v, { color = m.X_COLOR })
        local entries = coords:get_mob_matrix()
        print(entries[1][1].text, entries[2][1].text, coords.rect ~= nil, coords:family_leaves()[1].z_index)
        local c = m.vector_coordinate_label(m.Vector({ -1.4, 2.6 }))
        print(c:get_mob_matrix()[1][1].text, c:get_mob_matrix()[2][1].text, c:get_right()[1] < -1.4)
        lt:setup()
        print(#lt.moving_vectors, #lt.foreground_mobjects, #lt.transformable_labels)
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "2\t1\t1\t100");
    assert_eq!(logs[1], "$2$\t$1$\ttrue\t100");
    assert_eq!(logs[2], "$-1$\t$3$\ttrue");
    assert_eq!(logs[3], "0\t0\t0");
}

#[test]
fn colouring_keeps_background_rectangles_black() {
    // As manim's BackgroundRectangle: set_color and gradients skip it.
    let logs = run(r#"
        local label = m.vector_coordinate_label(m.Vector({ 2, 1 }), { color = m.X_COLOR })
        local x = label:get_mob_matrix()[1][1]
        print(label.rect.fill_color[1], x.background_rectangle.fill_color[1], label:get_color() == m.X_COLOR)
        local entries = m.Matrix({ 'x', 'y' }, { add_background_rectangles_to_entries = true })
        entries:set_color_by_gradient(m.YELLOW, m.PINK)
        print(entries:get_mob_matrix()[2][1].background_rectangle.fill_color[1])
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "0\t0\ttrue");
    assert_eq!(logs[1], "0");
}
