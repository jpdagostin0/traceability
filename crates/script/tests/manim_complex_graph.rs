//! get_complex_graph: |F(s)| over a complex plane, coloured by phase.

use pipeline_script::Runtime;

fn run(body: &str) -> Vec<String> {
    let mut runtime = Runtime::new();
    let source = format!("local m = require 'manim'\n{body}");
    runtime
        .load(&source)
        .unwrap_or_else(|e| panic!("{e}\n{source}"));
    runtime.take_logs()
}

#[test]
fn heights_are_the_magnitude_and_colours_the_phase() {
    let logs = run(r#"
        local plane = m.ComplexPlane({ x_range = { -2, 2, 1 }, y_range = { -2, 2, 1 }, width = 4, height = 4 })
        -- F(s) = 1 / s.
        local g = m.get_complex_graph(plane, function(x, y)
          local d = x * x + y * y
          return x / d, -y / d
        end, { resolution = { 4, 4 }, mesh_resolution = 2, max_height = false })
        local s = g[1]
        print(s.nu, s.nv, g:len(), g.mesh:len())
        -- Grid point (i, j) = (3, 2) is s = 1: height 1, phase 0 (red).
        local k = 3 * (2 * 5 + 3)
        print(string.format('%.3f %.3f %.3f', s.points[k + 1], s.points[k + 2], s.points[k + 3]))
        local c = s.vertex_colors[2 * 5 + 3 + 1]
        print(string.format('%.2f %.2f %.2f', c[1], c[2], c[3]))
        -- s = 2i: 1/s = -i/2, height 0.5, phase -90 degrees (violet).
        local k2 = 3 * (4 * 5 + 2)
        print(string.format('%.3f', s.points[k2 + 3]))
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "4\t4\t2\t4");
    assert_eq!(logs[1], "1.000 0.000 1.000");
    assert_eq!(logs[2], "0.75 0.25 0.25");
    assert_eq!(logs[3], "0.500");
}

#[test]
fn poles_are_capped_and_min_real_cuts_the_domain() {
    let logs = run(r#"
        local plane = m.ComplexPlane({ x_range = { -1, 1, 1 }, y_range = { -1, 1, 1 }, width = 2, height = 2 })
        local g = m.get_complex_graph(plane, function(x, y)
          local d = x * x + y * y
          return x / d, -y / d
        end, { resolution = { 2, 2 }, mesh_resolution = false, max_height = 3, min_real = 0 })
        local s = g[1]
        local top = 0
        for i = 3, #s.points, 3 do top = math.max(top, s.points[i]) end
        print(g:len(), top <= 3, string.format('%.3f', s.points[1]))
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "1\ttrue\t0.001");
}
