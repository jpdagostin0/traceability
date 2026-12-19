//! VectorField arrows and PhaseFlow trajectories.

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
fn vector_fields_grid_scale_and_colour_by_magnitude() {
    let logs = run(r#"
        local f = function(p) return m.vec(p[1], 0, 0) end
        local field = m.VectorField(f, { x_range = { -1, 1, 1 }, y_range = { 0, 1, 1 } })
        -- x = 0 is zero: skipped, leaving x = -1 and 1 at two heights.
        print(field:len(), field.func == f)
        local a = field[#field.submobjects]
        local s, e = a:get_start(), a:get_end()
        print(string.format('%.3f %.3f', s[1], e[1] - s[1]), string.format('%.3f', 0.45 * m.sigmoid(1)))
        local slow = m.VectorField(f, { x_range = { 0.1, 0.1, 1 }, y_range = { 0, 0, 1 }, colors = { m.BLUE, m.RED } })
        local fast = m.VectorField(f, { x_range = { 9, 9, 1 }, y_range = { 0, 0, 1 }, colors = { m.BLUE, m.RED },
          length_func = function(n) return n / 10 end })
        print(slow[1].stroke_color[3] > slow[1].stroke_color[1], fast[1].stroke_color[1] > fast[1].stroke_color[3])
        print(string.format('%.2f', fast[1]:get_end()[1] - 9))
        print(string.format('%06X', m.magnitude_color(1, { 0x000000, 0xFFFFFF }, 0, 2)))
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "4\ttrue");
    assert_eq!(logs[1], "1.000 0.329\t0.329");
    assert_eq!(logs[2], "true\ttrue");
    assert_eq!(logs[3], "0.90");
    assert_eq!(logs[4], "808080");
}

#[test]
fn phase_flow_moves_dots_along_the_field_at_any_time() {
    let logs = run(r#"
        local scene = m.Scene()
        -- Rotation: after virtual time pi/2 a dot at (1, 0) is at (0, 1).
        local rot = function(p) return m.vec(-p[2], p[1], 0) end
        local dots = m.VGroup(m.Dot(m.vec(1, 0, 0)), m.Dot(m.vec(2, 0, 0)))
        scene:add(dots)
        scene:play(m.PhaseFlow(rot, dots, { virtual_time = math.pi / 2, run_time = 2, apply_to_centers = true }))
        local function at(t)
          return scene:evaluate(t, function()
            local c1, c2 = dots[1]:get_center(), dots[2]:get_center()
            return string.format('%.2f %.2f %.2f %.2f', c1[1], c1[2], c2[1], c2[2])
          end)
        end
        print(at(2), at(1), at(0))
        -- Pointwise flow of a line: exponential growth along x.
        local line = m.Line(m.vec(1, 0, 0), m.vec(2, 0, 0))
        scene:play(m.PhaseFlow(function(p) return m.vec(p[1], 0, 0) end, line, { virtual_time = 1 }))
        local s, e = line:get_start(), line:get_end()
        print(string.format('%.3f %.3f', s[1], e[1]))
        -- Escaping points stop instead of overflowing.
        local far = m.flow_trajectory(function(p) return m.vec(p[1] ^ 3, 0, 0) end, m.vec(1, 0, 0), 5, 10)
        print(#far, far[#far - 2] < 1e3, far[#far - 2] == far[#far - 2])
        function pipeline.draw() end
    "#);
    assert_eq!(
        logs[0],
        "0.00 1.00 0.00 2.00\t0.71 0.71 1.41 1.41\t1.00 0.00 2.00 0.00"
    );
    assert_eq!(logs[1], "2.718 5.437");
    assert_eq!(logs[2], "33\ttrue\ttrue");
}
