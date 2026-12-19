//! VectorScene (Essence of Linear Algebra): vectors, their labels, the
//! basis vectors and coordinate columns read off a vector.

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
fn vectors_grow_and_get_labels_beside_their_middle() {
    let logs = run(r#"
        local scene = m.VectorScene()
        scene:lock_in_faded_grid()
        local v = scene:add_vector({ 1, 2 }, { color = m.MAROON_C })
        print(scene:duration())
        local label = scene:label_vector(v, 'v')
        print(scene:duration())
        local c = label:get_center()
        -- Left of the vector (1, 2): above the line y = 2x through its middle.
        print(c[2] > 2 * c[1])
        local basis = scene:get_basis_vectors()
        print(string.format('%.0f %.0f', basis[1]:get_end()[1], basis[2]:get_end()[2]))
        print(scene:get_basis_vector_labels():len())
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "1");
    assert_eq!(logs[1], "2");
    assert_eq!(logs[2], "true");
    assert_eq!(logs[3], "1 1");
    assert_eq!(logs[4], "2");
}

#[test]
fn vector_to_coords_walks_out_the_coordinates() {
    let logs = run(r#"
        local scene = m.VectorScene()
        local v = scene:add_vector({ 3, -2 }, { animate = false })
        local before = #scene.mobjects
        local array, x_line, y_line = scene:vector_to_coords(v)
        -- Three plays and a wait; cleaned up afterwards.
        print(scene:duration(), #scene.mobjects == before)
        print(array:get_mob_matrix()[1][1].text, array:get_mob_matrix()[2][1].text)
        print(string.format('%.0f %.0f', x_line:get_end()[1], y_line:get_end()[2]))
        -- The column sits right of a vector pointing right.
        print(array:get_left()[1] > 2.9)
        local w = m.Vector({ -5, 2 })
        print(m.vector_coordinate_label(w):get_right()[1] < -4.9)
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "4\ttrue");
    assert_eq!(logs[1], "$3$\t$-2$");
    assert_eq!(logs[2], "3 -2");
    assert_eq!(logs[3], "true");
    assert_eq!(logs[4], "true");
}

#[test]
fn a_vector_scene_can_be_three_d() {
    let logs = run(r#"
        local scene = m.VectorScene({ three_d = true })
        scene:add_vector({ 1, 1, 1 }, { animate = false })
        print(scene.three_d, scene:duration())
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "true\t0");
}

#[test]
fn colouring_a_backed_label_keeps_its_backing_black() {
    let logs = run(r#"
        local label = m.Tex('3'):add_background_rectangle()
        label:set_color(m.GREEN)
        local back, text = label.submobjects[1], label
        print(m.rgb(m.BLACK)[1] == back.fill_color[1], text.fill_color[2] > 0.5)
        back:set_color(m.RED)
        print(back.fill_color[1] > 0.5)
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "true\ttrue");
    assert_eq!(logs[1], "true");
}
