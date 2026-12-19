//! SurfaceMesh: grid lines over a surface, nudged along its normal.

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
fn mesh_lines_follow_the_surface_above_it() {
    let logs = run(r#"
        local s = m.Surface(function(u, v) return { u, v, u * u + v * v } end,
          { u_range = { -1, 1 }, v_range = { -1, 1 }, resolution = { 20, 10 } })
        local mesh = m.SurfaceMesh(s, { resolution = { 5, 3 }, stroke_color = m.BLUE, normal_nudge = 0.1 })
        print(#mesh.submobjects)
        -- First u-line: u = -1, v from -1 to 1, nudged inwards along the normal (about (2, 2, 1) / 3 at the corners).
        local first = mesh[1]
        local p = first.points
        print(#p / 3, string.format('%.3f %.3f', p[2], p[#p - 1]))
        -- Middle v-line (v = 0) passes the bottom at (0, 0, 0) lifted 0.1 straight up.
        local mid = mesh[7]
        local q = mid.points
        local k = 3 * 10
        print(string.format('%.3f %.3f %.3f', math.abs(q[k + 1]), math.abs(q[k + 2]), q[k + 3]))
        print(mid.stroke_width, mid.stroke_color[3] > mid.stroke_color[1])
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "8");
    assert_eq!(logs[1], "11\t-0.936 0.936");
    assert_eq!(logs[2], "0.000 0.000 0.100");
    assert_eq!(logs[3], "1\ttrue");
}

#[test]
fn degenerate_points_are_not_nudged() {
    let logs = run(r#"
        local cone = m.Surface(function(r, t) return { r * math.cos(t), r * math.sin(t), r } end,
          { u_range = { 0, 1 }, v_range = { 0, 2 * math.pi }, resolution = { 4, 8 } })
        local mesh = m.SurfaceMesh(cone, { resolution = { 2, 2 } })
        local p = mesh[1].points
        print(string.format('%.3f %.3f %.3f', p[1], p[2], p[3]))
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "0.000 0.000 0.000");
}
