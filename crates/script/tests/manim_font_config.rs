//! `m.config.font_size_for_unit_height`: font sizes (manimgl's by default).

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
fn default_sizes_are_manimgls() {
    let logs = run(r#"
        local tex, text = m.Tex('x^2'):get_height(), m.Text('Word'):get_width()
        m.config.font_size_for_unit_height = 144
        local gl_tex, gl_text = m.Tex('x^2'):get_height(), m.Text('Word'):get_width()
        m.config.font_size_for_unit_height = 108
        local big = m.Tex('x^2'):get_height()
        m.config.font_size_for_unit_height = nil
        print(string.format('%.2f %.2f %.2f', gl_tex / tex, gl_text / text, big / tex))
    "#);
    assert_eq!(logs[0], "1.00 1.00 1.33");
}

/// Font 48 is half a unit per em: the size of the TeX measured in the
/// 2016-2019 videos, so their 14.22-unit-wide layouts stay in the frame.
#[test]
fn font_48_is_half_a_unit_per_em() {
    let logs = run(r#"
        local t = m.Text('W')
        print(string.format('%.3f', t:get_height() / t.text_height))
    "#);
    assert_eq!(logs[0], "0.501");
}
