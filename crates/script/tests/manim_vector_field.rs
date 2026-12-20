//! VectorField (manimlib's mobject/vector_field.py): a grid of arrows
//! shortened by `length_func` and coloured by magnitude.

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
fn grid_lengths_and_colours() {
    let logs = run(r#"
        local field = m.VectorField(function(p) return m.vec(2 * p[1], 2 * p[2], 0) end, {
          x_min = -2, x_max = 2, y_min = -2, y_max = 2, delta_x = 1, delta_y = 1,
          length_func = function(n) return 0.5 end, max_magnitude = 4,
        })
        -- 25 grid points, the origin's zero vector is left out.
        print(#field.submobjects)
        local a = field[1]
        local s, e = a:get_start(), a:get_end()
        print(string.format('%.2f %.2f %.3f', s[1], s[2], m.norm(e - s)))
        print(string.format('%06x %06x', m.color_by_magnitude(0, 0, 2), m.color_by_magnitude(5, 0, 2)))
        print(string.format('%.3f', m.sigmoid(0)))
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "24");
    assert_eq!(logs[1], "-2.00 -2.00 0.500");
    assert_eq!(logs[2], format!("{:06x} {:06x}", 0x1c758a, 0xfc6255));
    assert_eq!(logs[3], "0.500");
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
        print(string.format('%06X', m.color_by_magnitude(1, 0, 2, { 0x000000, 0xFFFFFF })))
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "4\ttrue");
    assert_eq!(logs[1], "1.000 0.329\t0.329");
    assert_eq!(logs[2], "true\ttrue");
    assert_eq!(logs[3], "0.90");
    assert_eq!(logs[4], "808080");
}

#[test]
fn z_lifts_the_grid_and_arrows_keep_their_point() {
    let logs = run(r#"
        local field = m.VectorField(function(p) return m.vec(1, 0, 0) end,
          { x_range = { 0, 1, 1 }, y_range = { 0, 0, 1 }, z = -0.5 })
        local a = field[2]
        print(string.format('%.1f %.1f %.1f', a.field_point[1], a:get_start()[3], a:get_end()[3]))
        print(string.format('%.3f', a.field_magnitude), a.tip_length, a.max_tip_ratio, a.stroke_width)
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "1.0 -0.5 -0.5");
    assert_eq!(logs[1], "1.000\t0.15\t0.35\t3");
}
