//! PhaseFlow, ApplyToCentersPhaseFlow and flow_trajectory: points carried
//! along a vector field.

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
