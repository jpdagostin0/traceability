//! Parametric surfaces: Torus, SurfaceMesh and the 2015 VectorDraw.

use pipeline_script::Runtime;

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
fn torus_follows_manimgl_uv_func() {
    let (_, logs) = run(r#"
        local t = m.Torus({ r1 = 3, r2 = 1, resolution = { 8, 4 } })
        local lo, hi = t:get_bounds()
        print(string.format('%.2f %.2f %.2f %.2f', lo[1], hi[1], lo[3], hi[3]))
        -- u = 0, v = 0 is the inner equator: (r1 - r2, 0, 0).
        local p = t.points
        print(string.format('%.2f %.2f %.2f', p[1], p[2], math.abs(p[3])))
        local s = m.Sphere({ radius = 3, resolution = { 8, 4 } })
        local morph = m.Transform(s, t)
        print(t.kind, t.nu, t.nv)
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "-4.00 4.00 -1.00 1.00");
    assert_eq!(logs[1], "2.00 0.00 0.00");
    assert_eq!(logs[2], "surface\t8\t4");
}

#[test]
fn surface_mesh_draws_grid_lines_off_the_surface() {
    let (_, logs) = run(r#"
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
fn vector_draw_tracks_the_curve() {
    let (_, logs) = run(r#"
        local scene = m.Scene()
        local function f(t) return { 0.5 * t * math.cos(t), 0.5 * t * math.sin(t), 0 } end
        local anim = m.VectorDraw(f, { rate_func = m.linear })
        local group = anim.mobject
        scene:play(anim)
        print(scene:duration())
        local tip = group.vector.points
        local e = f(10)
        print(string.format('%.3f %.3f', tip[4] - e[1], tip[5] - e[2]))
        -- Halfway (linear): the vector ends at f(5), where the drawn curve ends.
        local v_end, c_end = scene:evaluate(3.5, function()
          return group.vector:get_end(), group.curve:get_end()
        end)
        local h = f(5)
        print(string.format('%.3f %.3f %.3f', v_end[1] - h[1], v_end[2] - h[2], c_end[1] - h[1]))
        print(#group.curve.points / 3)
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "7");
    assert_eq!(logs[1], "0.000 0.000");
    assert_eq!(logs[2], "0.000 0.000 0.000");
    assert_eq!(logs[3], "201");
}
