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

#[test]
fn surface_mesh_draws_grid_lines_off_the_surface() {
    let logs = run(r#"
        local t = m.Torus({ r1 = 3, r2 = 1, resolution = { 16, 8 } })
        local mesh = m.SurfaceMesh(t, { resolution = { 5, 3 }, normal_nudge = 0.1 })
        print(mesh:len())
        -- The first u-line (u = 0) is a circle of radius 1 + nudge about (3, 0, 0).
        local first = mesh[1].points
        local worst = 0
        for i = 1, #first, 3 do
          local d = math.sqrt((first[i] - 3) ^ 2 + first[i + 1] ^ 2 + first[i + 2] ^ 2)
          worst = math.max(worst, math.abs(d - 1.1))
        end
        print(worst < 0.02, #first / 3)
        -- A v-line (v = pi, the outer equator) runs round the axis at 4.1.
        local outer = mesh[7].points
        print(string.format('%.2f', math.sqrt(outer[1] ^ 2 + outer[2] ^ 2)), #outer / 3)
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "8");
    assert_eq!(logs[1], "true\t9");
    assert_eq!(logs[2], "4.10\t17");
}

#[test]
fn defaults_and_fractional_rows() {
    let logs = run(r#"
        local s = m.Surface(function(u, v) return { u, v, 0 } end,
          { u_range = { 0, 3 }, v_range = { 0, 1 }, resolution = { 3, 2 } })
        -- 3 u-lines over nu = 3: indices 0, 1.5, 3 -> u = 0, 1.5, 3 (interpolated).
        local mesh = m.SurfaceMesh(s, { resolution = { 3, 2 } })
        print(string.format('%.2f', mesh[2].points[1]))
        print(mesh[1].stroke_color[1] > 0.8, mesh[1].stroke_width, mesh[1].stroke_opacity)
        local faint = m.SurfaceMesh(s, { stroke_opacity = 0.4 })
        print(faint[1].stroke_opacity)
        -- Every surface in the family gets its own lines.
        local two = m.SurfaceMesh(m.VGroup(s, s:copy()), { resolution = 2 })
        print(#two.submobjects)
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "1.50");
    assert_eq!(logs[1], "true\t1\t1");
    assert_eq!(logs[2], "0.4");
    assert_eq!(logs[3], "8");
}
