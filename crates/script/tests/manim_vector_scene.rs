//! VectorScene (the linear algebra series' scene of arrows on a plane):
//! coordinate labels, vector labels, coordinates <-> arrows and ghost
//! movements, and backings keeping their colour under `set_color`.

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
fn coordinate_label_sits_beside_the_tip() {
    let logs = run(r#"
        local right = m.vector_coordinate_label(m.Vector({ 1, 2 }))
        local left = m.vector_coordinate_label(m.Vector({ -2, 3 }))
        print(right:get_left()[1] > 1, left:get_right()[1] < -2)
        local e = right:get_mob_matrix()
        print(e[1][1].text, e[2][1].text, right.rect.backing == right)
        local exact = m.vector_coordinate_label(m.Vector({ -2, -1.5 }), { integer_labels = false })
        print(exact:get_mob_matrix()[2][1].text)
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "true\ttrue");
    assert_eq!(logs[1], "$1$\t$2$\ttrue");
    assert_eq!(logs[2], "$-1.5$");
}

#[test]
fn backings_keep_their_colour() {
    let logs = run(r#"
        local t = m.Tex('x'):add_background_rectangle()
        t:set_color(m.RED)
        local back, text = t.background_rectangle, nil
        for _, leaf in ipairs(t:family_leaves()) do if not leaf.backing then text = leaf end end
        print(back.fill_color[1], text.fill_color[1] > 0.5)
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "0\ttrue");
}

#[test]
fn vector_scene_methods_play_on_the_timeline() {
    let logs = run(r#"
        local scene = m.VectorScene()
        local plane = scene:add_plane()
        local v = scene:add_vector({ 1, 2 })
        print(scene.time, plane == scene.plane)
        local label = scene:label_vector(v, 'v')
        print(scene.time, label:get_center()[1] < 0.5)
        local w = scene:add_vector({ 3, -1 }, { color = m.MAROON_B, animate = false })
        local wl = scene:get_vector_label(w, 'w', { direction = 'right' })
        print(wl:get_center()[2] < -0.5, scene.time)
        local before = #scene.mobjects
        local array, x_line, y_line = scene:vector_to_coords(v)
        print(scene.time, #scene.mobjects == before, string.format('%.1f %.1f', y_line:get_end()[1], y_line:get_end()[2]))
        scene:vector_to_coords(v, { clean_up = false })
        print(#scene.mobjects > before)
        scene:coords_to_vector({ 3, -1 })
        print(scene.time)
        scene:show_ghost_movement(v)
        print(scene.time)
        scene:install()
    "#);
    assert_eq!(logs[0], "1\ttrue");
    assert_eq!(logs[1], "2\ttrue");
    assert_eq!(logs[2], "true\t2");
    // Two steps, a wait, the column, a wait.
    assert_eq!(logs[3], "7\ttrue\t1.0 2.0");
    assert_eq!(logs[4], "true");
    // write, wait, x, x line, y, y line, arrow, wait.
    assert_eq!(logs[5], "20");
    assert_eq!(logs[6], "22");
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
fn a_shared_scene_takes_vector_scene_methods() {
    let logs = run(r#"
        local scene = m.Scene()
        print(scene:setup_vector_scene() == scene, scene.label_vector ~= nil)
        scene:setup_linear_transformation()
        scene:setup_vector_scene()
        print(scene.apply_matrix ~= nil)
        local plane, axes = scene:lock_in_faded_grid()
        print(plane ~= scene.plane, axes ~= nil)
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "true\ttrue");
    assert_eq!(logs[1], "true");
    assert_eq!(logs[2], "true\ttrue");
}
