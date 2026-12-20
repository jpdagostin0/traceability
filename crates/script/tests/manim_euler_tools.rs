//! VFadeIn/VFadeOut, GlowDot, ComplexPlane labels and the spring-mass
//! system with its motion.

use pipeline_script::Runtime;

/// Loads `body` (with `m` the manim module) and returns what it printed.
fn run(body: &str) -> Vec<String> {
    let mut runtime = Runtime::new();
    let source = format!(
        "local m = require 'manim'\n{body}\nif not pipeline.draw then function pipeline.draw() end end"
    );
    runtime
        .load(&source)
        .unwrap_or_else(|e| panic!("{e}\n{source}"));
    runtime.take_logs()
}

#[test]
fn v_fades_draw_redrawn_mobjects_and_remove_at_the_end() {
    let logs = run(r#"
        local scene = m.Scene()
        local x = m.ValueTracker(1)
        local dyn = m.always_redraw(function() return m.Dot(m.RIGHT * x:get_value()) end)
        local a = m.VFadeIn(dyn)
        scene:play(a)
        -- Halfway the built dot is drawn at half opacity (smooth(0.5) = 0.5).
        local states = a:_states(0.5)
        print(#states, string.format('%.2f', states[1].fill_opacity))
        local out = m.VFadeOut(dyn)
        scene:play(out)
        print(#scene.mobjects)
        local both = m.VFadeInThenOut(m.Square())
        print(string.format('%.2f', both:_states(both.rate_func(0.5))[1].stroke_opacity))
        scene:install()
    "#);
    assert_eq!(logs[0], "1\t0.50");
    assert_eq!(logs[1], "0");
    assert_eq!(logs[2], "1.00");
}

#[test]
fn glow_dot_is_a_core_inside_a_glow() {
    let logs = run(r#"
        local g = m.GlowDot(m.UP, { color = m.RED, radius = 0.5 })
        local c = g:get_center()
        print(g:len(), string.format('%.2f %.2f %.2f', c[1], c[2], g:get_width()))
        local d = m.GlowDot({ color = m.GREEN })
        print(string.format('%.2f', d:get_center()[2]), d.core ~= nil)
    "#);
    assert_eq!(logs[0], "7\t0.00 1.00 1.00");
    assert_eq!(logs[1], "0.00\ttrue");
}

#[test]
fn complex_plane_labels_the_imaginary_axis_with_i() {
    let logs = run(r#"
        local plane = m.ComplexPlane({ x_range = { -2, 2 }, y_range = { -2, 2 }, width = 4, height = 4 })
        local labels = plane:add_coordinate_labels()
        local ys = {}
        for _, l in ipairs(labels[2].submobjects) do ys[#ys + 1] = l.text end
        print(table.concat(ys, ' '))
        local p = plane:n2p(1, -1)
        local x, y = plane:p2n(p)
        print(string.format('%.2f %.2f %.2f %.2f', p[1], p[2], x, y))
    "#);
    assert_eq!(
        logs[0],
        "$\\displaystyle -2i$ $\\displaystyle -i$ $\\displaystyle i$ $\\displaystyle 2i$"
    );
    assert_eq!(logs[1], "1.00 -1.00 1.00 -1.00");
}

#[test]
fn spring_mass_stretches_and_moves_like_the_ode() {
    let logs = run(r#"
        local s = m.SpringMassSystem({ x0 = 2, equilibrium_length = 5, mass_width = 1 })
        print(string.format('%.2f %.2f', s.mass:get_center()[1], s:get_x()))
        local left = s.spring:get_start()[1]
        s:set_x(-1)
        print(string.format('%.2f %.2f', s.mass:get_center()[1], s.spring:get_start()[1] - left))
        -- No damping: x = cos(sqrt(k) t).
        local f = m.spring_motion({ x0 = 1, k = 4, mu = 0 })
        local x, v = f(math.pi / 4)
        print(string.format('%.3f %.3f', x, v))
        local g = m.spring_motion({ x0 = 1, k = 4, mu = 1 })
        print(string.format('%.3f', g(10)))
    "#);
    assert_eq!(logs[0], "2.00 2.00");
    assert_eq!(logs[1], "-1.00 0.00");
    assert_eq!(logs[2], "0.000 -2.000");
    assert_eq!(logs[3], "0.007");
}
