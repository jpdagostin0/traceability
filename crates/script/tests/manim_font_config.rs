//! `m.config.font_size_for_unit_height`: manimgl's font sizes.

use pipeline_script::Runtime;

/// The lines `body` prints, run after `local m = require 'manim'`.
fn run(body: &str) -> Vec<String> {
    let mut runtime = Runtime::new();
    let source = format!("local m = require 'manim'\n{body}\nfunction pipeline.draw() end");
    runtime
        .load(&source)
        .unwrap_or_else(|e| panic!("{e}\n{source}"));
    runtime.take_logs()
}

#[test]
fn manimgl_font_sizes_are_three_quarters() {
    let logs = run(r#"
        local old_tex, old_text = m.Tex('x^2'):get_height(), m.Text('Word'):get_width()
        m.config.font_size_for_unit_height = 144
        local tex, text = m.Tex('x^2'):get_height(), m.Text('Word'):get_width()
        m.config.font_size_for_unit_height = nil
        print(string.format('%.2f %.2f', tex / old_tex, text / old_text))
        print(string.format('%.2f', m.Tex('x^2'):get_height() / old_tex))
    "#);
    assert_eq!(logs[0], "0.75 0.75");
    assert_eq!(logs[1], "1.00");
}
