//! VectorField (2017 manim): a grid of arrows shortened by `length_func`
//! and coloured by magnitude.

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
