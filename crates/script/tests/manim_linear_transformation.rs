//! The 2016 LinearTransformationScene extras: turning a running scene into
//! one, the unit square, vector labels, inverse transposes and manim's
//! default path arc for rotations.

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
fn setup_on_a_running_scene() {
    let logs = run(r#"
        local scene = m.Scene()
        scene:add(m.Circle())
        scene:wait(1)
        scene:setup_linear_transformation({ show_basis_vectors = true })
        print(#scene.mobjects, scene.i_hat ~= nil, scene.plane ~= nil, scene.time)
        scene:add_unit_square()
        local e = scene.square:get_corner(m.UR)
        print(string.format('%.2f %.2f', e[1], e[2]))
        scene:apply_transposed_matrix({ { 3, 0 }, { 2, 1 } }, { path_arc = 0 })
        e = scene.square:get_corner(m.UR)
        print(string.format('%.2f %.2f %.1f', e[1], e[2], scene.time))
        scene:apply_inverse_transpose({ { 3, 0 }, { 2, 1 } })
        local i = scene.i_hat:get_end()
        print(string.format('%.2f %.2f', i[1], i[2]))
        function pipeline.draw() end
    "#);
    // Background plane, plane, i-hat and j-hat.
    assert_eq!(logs[0], "4\ttrue\ttrue\t1");
    assert_eq!(logs[1], "1.00 1.00");
    assert_eq!(logs[2], "5.00 1.00 4.0");
    assert_eq!(logs[3], "1.00 0.00");
}

#[test]
fn inverse_transpose_and_maps() {
    let logs = run(r#"
        local inv = m.inverse_transpose({ { 2, 1 }, { 2, 3 } })
        print(string.format('%.2f %.2f %.2f %.2f', inv[1][1], inv[1][2], inv[2][1], inv[2][2]))
        local scene = m.LinearTransformationScene()
        local f = scene:get_transposed_matrix_transformation({ { 2, 1 }, { 2, 3 } })
        local p = f({ 1, 1, 0 })
        print(string.format('%.1f %.1f', p[1], p[2]))
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "0.75 -0.25 -0.50 0.50");
    assert_eq!(logs[1], "4.0 4.0");
}

#[test]
fn rotations_follow_an_arc() {
    // A quarter turn: halfway through, i-hat is on the arc, not the chord.
    let logs = run(r#"
        local scene = m.LinearTransformationScene()
        scene:apply_transposed_matrix({ { 0, 1 }, { -1, 0 } }, { rate_func = m.linear })
        local e = scene:evaluate(1.5, function() return scene.i_hat:get_end() end)
        print(string.format('%.2f', math.sqrt(e[1] ^ 2 + e[2] ^ 2)))
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "1.00");
}

#[test]
fn vector_labels_sit_beside_the_middle() {
    let logs = run(r#"
        local scene = m.LinearTransformationScene({ show_basis_vectors = false })
        local v = scene:add_vector({ 2, 0 }, { animate = false })
        local left = scene:get_vector_label(v, 'v')
        local right = scene:get_vector_label(v, 'v', { direction = 'right' })
        print(left:get_center()[2] > 0, right:get_center()[2] < 0,
          string.format('%.1f', left:get_center()[1]))
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "true\ttrue\t1.0");
}
