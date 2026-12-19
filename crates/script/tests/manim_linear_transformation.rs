//! Linear transformation scene helpers (Essence of Linear Algebra ports):
//! set up on a shared scene, unit square, path arcs, transformable labels,
//! det text and blobs.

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
fn setup_on_a_shared_scene() {
    let logs = run(r#"
        local scene = m.Scene()
        scene:add(m.Circle())
        scene:setup_linear_transformation({ show_coordinates = true })
        local square = scene:add_unit_square()
        scene:apply_transposed_matrix({ { 3, 0 }, { 0, 2 } })
        local lo, hi = square:get_bounds()
        print(string.format('%.2f %.2f %.2f', hi[1], hi[2], scene.i_hat:get_end()[1]))
        scene:setup_linear_transformation()
        print(#scene.transformable_mobjects, scene.square == nil or scene.square == square)
        scene:install()
    "#);
    assert_eq!(logs[0], "3.00 2.00 3.00");
    assert_eq!(logs[1], "1\ttrue");
}

#[test]
fn net_rotation_is_the_path_arc() {
    let logs = run(r#"
        print(string.format('%.4f', m.net_rotation({ { -1, 0 }, { 0, 1 } })))
        print(string.format('%.4f', m.net_rotation({ { 0, -1 }, { 1, 0 } })))
        print(string.format('%.4f', m.net_rotation({ { 3, 0 }, { 0, 2 } })))
        local scene = m.Scene()
        scene:setup_linear_transformation()
        -- Halfway through a quarter turn i-hat is on the diagonal, not
        -- cutting the chord.
        scene:apply_matrix({ { 0, -1 }, { 1, 0 } }, { run_time = 2, rate_func = m.linear })
        local e = scene:evaluate(1, function() return scene.i_hat:get_end() end)
        print(string.format('%.2f %.2f', e[1], e[2]))
        scene:install()
    "#);
    // manim's mean of the two angles: i-hat turns pi, j-hat 0.
    assert_eq!(logs[0], "1.5708");
    assert_eq!(logs[1], "1.5708");
    assert_eq!(logs[2], "0.0000");
    assert_eq!(logs[3], "0.71 0.71");
}

#[test]
fn transformable_labels_follow_their_vectors() {
    let logs = run(r#"
        local scene = m.Scene()
        scene:setup_linear_transformation()
        local i_label, j_label = scene:get_basis_vector_labels()
        scene:add_transformable_label(scene.i_hat, i_label)
        scene:add_transformable_label(scene.j_hat, j_label)
        scene:apply_transposed_matrix({ { 2, 0 }, { 0, 3 } })
        local c = i_label:get_center()
        print(c[1] > 2, c[2] < 0)
        c = j_label:get_center()
        print(c[2] > 3, c[1] < 0)
        scene:install()
    "#);
    assert_eq!(logs[0], "true\ttrue");
    assert_eq!(logs[1], "true\ttrue");
}

#[test]
fn moving_mobjects_turn_into_their_target() {
    let logs = run(r#"
        local scene = m.Scene()
        scene:setup_linear_transformation()
        local label = m.Square({ side_length = 1 }):move_to(m.vec(1, 1, 0))
        local target = m.Square({ side_length = 2 })
        scene:add_moving_mobject(label, target)
        scene:apply_transposed_matrix({ { 2, 0 }, { 0, 2 } })
        local c = label:get_center()
        print(string.format('%.2f %.2f %.2f', c[1], c[2], label:get_width()))
        scene:install()
    "#);
    assert_eq!(logs[0], "2.00 2.00 2.00");
}

#[test]
fn det_text_and_blobs() {
    let logs = run(r#"
        local mx = m.Matrix({ { 1, 2 }, { 3, 4 } })
        local d = m.get_det_text(mx, -2)
        print(d:len(), d.l_paren:get_right()[1] < mx:get_left()[1], d.r_paren:get_left()[1] > mx:get_right()[1])
        print(m.get_det_text(mx):len())
        local blob = m.Blob({ height = 3, random_seed = 5, random_nudge_size = 0.2 })
        print(string.format('%.2f', blob:get_height()), blob:probably_contains(m.ORIGIN),
          blob:probably_contains(m.vec(3, 0, 0)))
        local again = m.Blob({ height = 3, random_seed = 5, random_nudge_size = 0.2 })
        print(again.points[4] == blob.points[4])
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "5\ttrue\ttrue");
    assert_eq!(logs[1], "3");
    assert_eq!(logs[2], "3.00\ttrue\tfalse");
    assert_eq!(logs[3], "true");
}
