//! VectorScene (eola): faded grids, vector labels and basis labels, and the
//! LinearTransformationScene additions (titles, matrix point maps, setting
//! up an existing scene, number labels of a line).

use pipeline_script::Runtime;

/// Loads `body` (with `m` the manim module) and returns what it printed.
fn run(body: &str) -> Vec<String> {
    let mut runtime = Runtime::new();
    let source = format!("local m = require 'manim'\n{body}\nfunction pipeline.draw() end");
    runtime
        .load(&source)
        .unwrap_or_else(|e| panic!("{e}\n{source}"));
    runtime.take_logs()
}

#[test]
fn vector_labels_sit_beside_the_middle_or_past_the_tip() {
    let logs = run(r#"
        local scene = m.VectorScene()
        local plane, axes = scene:lock_in_faded_grid()
        local v = scene:add_vector({ 2, 0 }, { animate = false })
        local left = scene:get_vector_label(v, 'v')
        local right = scene:get_vector_label(v, 'v', { direction = 'right' })
        local tip = scene:get_vector_label(v, 'w', { at_tip = true })
        print(left.submobjects[1] == left.background_rectangle, string.format('%.2f', left:get_x()))
        print(left:get_y() > 0, right:get_y() < 0, tip:get_x() > 2, math.abs(tip:get_y()) < 1e-9)
        local labels = scene:get_basis_vector_labels()
        print(#labels.submobjects, scene:duration())
        scene:label_vector(v, 'v')
        print(scene:duration(), plane ~= nil, axes ~= nil)
    "#);
    assert_eq!(logs[0], "true\t1.00");
    assert_eq!(logs[1], "true\ttrue\ttrue\ttrue");
    assert_eq!(logs[2], "2\t0");
    assert_eq!(logs[3], "1\ttrue\ttrue");
}

#[test]
fn transformation_scenes_take_over_a_scene_and_map_points() {
    let logs = run(r#"
        local scene = m.ThreeDScene()
        scene:wait(2)
        local lts = m.LinearTransformationScene({ scene = scene, show_basis_vectors = false })
        print(lts == scene, scene.three_d, scene:duration(), #scene.moving_vectors)
        lts:add_title('Input space')
        print(scene.title_mobject ~= nil, scene.title_mobject.z_index, scene.title)
        local f = lts:get_transposed_matrix_transformation({ { 1, 0 }, { 2, 0 } })
        local g = lts:get_matrix_transformation({ { 1, 2 }, { 0, 0 } })
        print(tostring(f({ 1, 1, 0 })), tostring(g({ 1, 1, 0 })))
        local v = lts:add_vector({ 0, 1 }, { animate = false })
        lts:apply_transposed_matrix({ { 1, 0 }, { 2, 0 } })
        print(tostring(v:get_end()), scene:duration())
        local label = lts:get_vector_label(v, 'v')
        print(label.background_rectangle ~= nil)
    "#);
    assert_eq!(logs[0], "true\ttrue\t2\t0");
    assert_eq!(logs[1], "true\t100\tnil");
    assert_eq!(logs[2], "(3, 0, 0)\t(3, 0, 0)");
    assert_eq!(logs[3], "(2, 0, 0)\t5");
    assert_eq!(logs[4], "true");
}

#[test]
fn number_lines_hand_out_their_number_labels() {
    let logs = run(r#"
        local line = m.NumberLine({ x_range = { -3, 3, 1 } })
        local numbers = line:get_number_mobjects()
        print(#numbers.submobjects, line:get_number_mobjects() == numbers)
    "#);
    assert_eq!(logs[0], "6\ttrue");
}
