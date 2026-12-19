//! Tex parts split around `\over`: only the part holding the `\over` draws
//! the fraction bar, so parts moved apart don't drag copies of it along.

use pipeline_script::Runtime;

fn run(body: &str) -> Vec<String> {
    let mut runtime = Runtime::new();
    let source = format!("local m = require 'manim'\n{body}\nfunction pipeline.draw() end");
    runtime
        .load(&source)
        .unwrap_or_else(|e| panic!("{e}\n{source}"));
    runtime.take_logs()
}

#[test]
fn only_the_over_part_draws_the_bar() {
    let logs = run(r#"
        local tex = m.Tex('{d', '(', 'df', ')', '\\over', '(dx)^2}')
        for i = 1, tex:len() do print(tex[i].text) end
    "#);
    let bar_group = |shown: bool| {
        format!(
            "{{\\textcolor{{{}}}{{",
            if shown { "currentColor" } else { "transparent" }
        )
    };
    for (i, text) in logs.iter().enumerate() {
        assert!(
            text.starts_with(&format!("${}", bar_group(i == 4))),
            "{i}: {text}"
        );
        assert!(text.ends_with("}}$"), "{text}");
    }
    // The part's own content stays in its colour.
    assert!(
        logs[2].contains("\\textcolor{currentColor}{df}"),
        "{}",
        logs[2]
    );
}

#[test]
fn top_level_over_wraps_the_whole_expression() {
    let logs = run(r#"
        local tex = m.Tex('a', '\\over', 'b')
        for i = 1, tex:len() do print(tex[i].text) end
        print(m.Tex('a', '=', 'b')[1].text)
    "#);
    assert!(
        logs[0].starts_with("$\\textcolor{transparent}{"),
        "{}",
        logs[0]
    );
    assert!(
        logs[1].starts_with("$\\textcolor{currentColor}{"),
        "{}",
        logs[1]
    );
    assert_eq!(
        logs[3],
        "$\\textcolor{currentColor}{a} \\textcolor{transparent}{=} \\textcolor{transparent}{b}$"
    );
}
