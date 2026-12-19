//! BackgroundRectangles keep their colour when the mobject they back is
//! coloured (`set_color`, `set_color_by_gradient`, `get_color`), as in manim.

use pipeline_script::Runtime;

/// Loads `body` (with `m` the manim module) and returns what it printed.
fn run(body: &str) -> Vec<String> {
    let mut runtime = Runtime::new();
    let source = format!("local m = require 'manim'\n{body}\nfunction pipeline.draw() end");
    runtime
        .load(&source)
        .unwrap_or_else(|e| panic!("{e}\n{source}"));
    runtime.take_logs()
}

#[test]
fn set_color_skips_backings_unless_coloured_itself() {
    let logs = run(r#"
        local t = m.Tex('x'):add_background_rectangle()
        t:set_color(m.RED)
        local back, text = t.background_rectangle, nil
        for _, leaf in ipairs(t:family_leaves()) do if not leaf.backing then text = leaf end end
        print(back.fill_color[1], text.fill_color[1] > 0.5, t:get_color() == m.RED)
        back:set_color(m.BLUE)
        print(back.fill_color[3] > 0.5, back:get_color() == m.BLUE)
    "#);
    assert_eq!(logs[0], "0\ttrue\ttrue");
    assert_eq!(logs[1], "true\ttrue");
}

#[test]
fn matrix_columns_and_gradients_keep_entry_backings() {
    let logs = run(r#"
        local matrix = m.Matrix({ { 1, 2 }, { 3, 4 } })
        matrix:add_background_to_entries()
        matrix:get_columns()[1]:set_color(m.GREEN)
        local entry = matrix:get_mob_matrix()[1][1]
        local back = entry.background_rectangle
        print(back:get_color() == m.BLACK, entry:get_color() == m.GREEN)
        matrix:set_color_by_gradient(m.RED, m.BLUE)
        print(back:get_color() == m.BLACK)
    "#);
    assert_eq!(logs[0], "true\ttrue");
    assert_eq!(logs[1], "true");
}
