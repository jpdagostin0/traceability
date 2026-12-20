//! Surfaces of quad faces (FacetedSurface, FacetedSphere) and 3D shading.

use pipeline_script::Runtime;

/// Loads `body` (with `m` the manim module) and returns what it printed.
fn run(body: &str) -> (Runtime, Vec<String>) {
    let mut runtime = Runtime::new();
    let source = format!("local m = require 'manim'\n{body}");
    runtime
        .load(&source)
        .unwrap_or_else(|e| panic!("{e}\n{source}"));
    let logs = runtime.take_logs();
    (runtime, logs)
}

#[test]
fn spheres_are_checkerboards_of_quads() {
    let (_, logs) = run(r#"
        local s = m.FacetedSphere({ radius = 2, resolution = { 4, 8 } })
        print(s:len(), s.radius, string.format('%.2f %.2f', s:get_width(), s:get_height()))
        local f = s[1]
        local a = f:get_anchors()
        print(#a, f.u_index, f.v_index, f.shade_in_3d)
        -- u runs from the north pole down, v around.
        print(string.format('%.2f %.2f', a[1][3], a[2][3]))
        print(s[1].fill_color[1] == s[3].fill_color[1], s[1].fill_color[1] == s[2].fill_color[1])
        local us, vs = s:get_u_values_and_v_values()
        print(#us, #vs)
        s:set_fill_by_checkerboard(m.RED, m.RED)
        print(s[1].fill_color[1] == s[2].fill_color[1])
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "32\t2\t4.00 4.00");
    assert_eq!(logs[1], "4\t0\t0\ttrue");
    assert_eq!(logs[2], "2.00 1.41");
    assert_eq!(logs[3], "true\tfalse");
    assert_eq!(logs[4], "5\t9");
    assert_eq!(logs[5], "true");
}

#[test]
fn shaded_faces_draw_in_three_d_scenes() {
    let (mut runtime, logs) = run(r#"
        local scene = m.ThreeDScene()
        local s = m.FacetedSphere({ resolution = { 6, 12 } })
        scene:add(s)
        scene:play(m.Rotate(s, 1, { axis = m.OUT }))
        local flat = m.Square():set_shade_in_3d(false)
        print(flat.shade_in_3d, s[5]:copy().shade_in_3d)
        scene:install()
    "#);
    assert_eq!(logs[0], "false\ttrue");
    let frame = runtime.frame(0.5).expect("frame");
    assert!(!frame.drawing.positions.is_empty());
    // Two checkerboard colours, shaded per face: many distinct fills.
    let mut colors: Vec<[u32; 3]> = frame
        .drawing
        .colors
        .iter()
        .map(|c| {
            [
                (c[0] * 1e4) as u32,
                (c[1] * 1e4) as u32,
                (c[2] * 1e4) as u32,
            ]
        })
        .collect();
    colors.sort();
    colors.dedup();
    assert!(colors.len() > 10, "{} colours", colors.len());
}
