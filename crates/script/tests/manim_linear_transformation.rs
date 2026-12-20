//! LinearTransformationScene (the Essence of Linear Algebra's transformed
//! grid), set up on a shared scene as the chapter ports do: planes and basis
//! vectors, matrices played with manim's path arcs, vectors rebuilt at their
//! new tips, transformable labels, moving mobjects, titles and unit squares.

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
fn a_shared_scene_becomes_a_linear_transformation_scene() {
    let logs = run(r#"
        local scene = m.Scene()
        local old = m.Square()
        scene:add(old)
        print(scene:setup_linear_transformation() == scene, #scene.moving_vectors)
        local kept = true
        for _, mob in ipairs(scene.mobjects) do if mob == old then kept = false end end
        print(kept, scene.i_hat:get_color() == m.X_COLOR, scene.background_plane:family_leaves()[1].z_index)
        scene:add(old)
        scene:setup_linear_transformation({ clear = false, show_basis_vectors = false,
          foreground_plane_kwargs = { x_radius = 3, y_radius = 2, secondary_line_ratio = 0 } })
        local still = false
        for _, mob in ipairs(scene.mobjects) do if mob == old then still = true end end
        print(still, scene.i_hat == nil, #scene.moving_vectors, scene.plane.x_range[2], scene.plane.y_range[2])
    "#);
    assert_eq!(logs[0], "true\t2");
    assert_eq!(logs[1], "true\ttrue\t-10");
    assert_eq!(logs[2], "true\ttrue\t0\t3\t2");
}

#[test]
fn matrices_move_vectors_labels_and_mobjects() {
    let logs = run(r#"
        local scene = m.Scene()
        scene:setup_linear_transformation()
        local v = scene:add_vector({ -1, 2 })
        local label = scene:add_transformable_label(scene.i_hat, '\\hat{\\imath}', { new_label = 'L(\\hat{\\imath})' })
        local dot = m.Dot(m.RIGHT)
        scene:add_moving_mobject(dot)
        local card = m.Square({ side_length = 0.5 }):move_to({ 3, 3, 0 })
        local card_target = m.Circle({ radius = 0.2 })
        scene:add_moving_mobject(card, card_target)
        local before = scene:duration()
        scene:apply_transposed_matrix({ { 1, -2 }, { 3, 0 } })
        local function p(q) return string.format('%.2f %.2f', q[1], q[2]) end
        print(string.format('%.2f', scene:duration() - before), p(v:get_end()), p(scene.i_hat:get_end()))
        print(p(dot:get_center()), p(card:get_center()), string.format('%.1f', card:get_width()))
        -- Arrows are rebuilt, not sheared: the tip keeps its length.
        print(string.format('%.2f', scene.i_hat.tip_length), label.lt_target_text)
        local lc = label:get_center()
        print(lc[1] > 0.5 and lc[2] > -1)
    "#);
    assert_eq!(logs[0], "3.00\t5.00 2.00\t1.00 -2.00");
    // (3, 3) goes to (12, -6); the card turns into its target there.
    assert_eq!(logs[1], "1.00 -2.00\t12.00 -6.00\t0.4");
    assert_eq!(logs[2], "0.35\tL(\\hat{\\imath})");
    assert_eq!(logs[3], "true");
}

#[test]
fn matrices_turn_along_their_mean_rotation() {
    let logs = run(r#"
        local function p(x) return string.format('%.3f', x) end
        print(p(m.net_rotation({ { 0, -1 }, { 1, 0 } })), p(m.net_rotation({ { 1, 1 }, { 0, 1 } })))
        local scene = m.Scene()
        scene:setup_linear_transformation()
        scene:apply_matrix({ { 0, -1 }, { 1, 0 } }, { run_time = 2 })
        local e = scene.i_hat:get_end()
        print(p(e[1]), p(e[2]))
        local inv = m.inverse_transpose({ { 1, 2 }, { 3, 4 } })
        print(p(inv[1][1]), p(inv[1][2]), p(inv[2][1]), p(inv[2][2]))
        scene:apply_inverse_transpose({ { 0, 1 }, { -1, 0 } }, { run_time = 0 })
        print(p(scene.i_hat:get_end()[1]), p(scene:duration()))
    "#);
    assert_eq!(logs[0], "1.571\t-0.393");
    assert_eq!(logs[1], "0.000\t1.000");
    assert_eq!(logs[2], "-2.000\t1.000\t1.500\t-0.500");
    // run_time 0 jumps: the quarter turn is undone without taking time.
    assert_eq!(logs[3], "1.000\t2.000");
}

#[test]
fn matrix_maps_are_rows_first_and_transposed() {
    let logs = run(r#"
        local scene = m.LinearTransformationScene()
        local f = scene:get_matrix_transformation({ { 0, -1 }, { 1, 0 } })
        local g = scene:get_transposed_matrix_transformation({ { 0, -1 }, { 1, 0 } })
        local function p(q) return string.format('%.0f %.0f', q[1], q[2]) end
        print(p(f({ 1, 0, 0 })), p(g({ 1, 0, 0 })))
        local h = scene:get_matrix_transformation({ { 1, 0, 2 }, { 0, 1, 3 } })
        print(p(h({ 0, 0, 1 })))
    "#);
    assert_eq!(logs[0], "0 1\t0 -1");
    assert_eq!(logs[1], "2 3");
}

#[test]
fn titles_unit_squares_and_forgotten_mobjects() {
    let logs = run(r#"
        local scene = m.Scene({ title = 'Chapter' })
        scene:setup_linear_transformation()
        scene:add_title('Stretches space', { scale_factor = 1 })
        print(scene.title, scene.title_mobject:family_leaves()[2].z_index, scene.title_mobject:get_top()[2] > 3)
        print(scene:add_unit_square() == scene, string.format('%.1f', scene.square:get_width()))
        local frozen = m.Dot({ 1, 1, 0 })
        scene:add_transformable_mobject(frozen)
        scene:forget(frozen)
        scene:apply_matrix({ { 2, 0 }, { 0, 2 } })
        print(string.format('%.1f %.1f', frozen:get_center()[1], scene.square:get_width()))
    "#);
    assert_eq!(logs[0], "Chapter\t100\ttrue");
    assert_eq!(logs[1], "true\t1.0");
    assert_eq!(logs[2], "1.0 2.0");
}

#[test]
fn a_zoomed_scene_keeps_zooming_as_a_linear_transformation_scene() {
    let logs = run(r#"
        local scene = m.ZoomedScene()
        scene:setup_linear_transformation({ show_basis_vectors = false })
        print(type(scene.activate_zooming), type(scene.apply_matrix), type(scene.add_vector))
        local cls = getmetatable(scene)
        -- Setting up again, or as a VectorScene, keeps the same class.
        scene:setup_linear_transformation()
        scene:setup_vector_scene()
        print(getmetatable(scene) == cls, #scene.moving_vectors)
        scene:activate_zooming()
        scene:apply_matrix({ { 2, 0 }, { 0, 1 } }, { run_time = 1 })
        print(string.format('%.1f', scene.i_hat:get_end()[1]), scene:duration())
        -- A VectorScene set up on a zoomed scene first, then an LTS.
        local other = m.ZoomedScene()
        other:setup_vector_scene()
        print(type(other.activate_zooming), type(other.vector_to_coords), other.apply_matrix == nil)
        other:setup_linear_transformation()
        print(type(other.activate_zooming), type(other.apply_matrix), getmetatable(other) == cls)
        -- Plain scenes still get the plain classes.
        local plain = m.Scene()
        plain:setup_linear_transformation()
        print(plain.activate_zooming == nil, getmetatable(plain) ~= cls)
    "#);
    assert_eq!(logs[0], "function\tfunction\tfunction");
    assert_eq!(logs[1], "true\t2");
    assert_eq!(logs[2], "2.0\t1");
    assert_eq!(logs[3], "function\tfunction\ttrue");
    assert_eq!(logs[4], "function\tfunction\ttrue");
    assert_eq!(logs[5], "true\ttrue");
}
