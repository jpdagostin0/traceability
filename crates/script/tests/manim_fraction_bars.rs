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
            text.starts_with(&format!("$\\displaystyle {}", bar_group(i == 4))),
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
        logs[0].starts_with("$\\displaystyle \\textcolor{transparent}{"),
        "{}",
        logs[0]
    );
    assert!(
        logs[1].starts_with("$\\displaystyle \\textcolor{currentColor}{"),
        "{}",
        logs[1]
    );
    assert_eq!(
        logs[3],
        "$\\displaystyle \\textcolor{currentColor}{a} \\textcolor{transparent}{=} \\textcolor{transparent}{b}$"
    );
}

/// manim's `'1 + \\frac{1}{', 'x', '}'`: the `\frac` whose denominator is
/// in later parts becomes an owned `\over` group, not a `\frac` cut off by
/// its part's colour group (a MathJax error bar on the GPU).
#[test]
fn a_frac_left_open_becomes_an_owned_over() {
    let logs = run(r#"
        local tex = m.Tex('f(', 'x', ') = 1 + \\frac{1}{', 'x', '}')
        print(tex[3].text)
        print(tex[4].text)
    "#);
    // Part 3 owns the bar and its numerator; part 4 is the denominator.
    assert!(!logs[0].contains("\\frac"), "{}", logs[0]);
    assert!(
        logs[0].contains("{\\textcolor{currentColor}{\\textcolor{currentColor}{1 }\\over"),
        "{}",
        logs[0]
    );
    assert!(
        logs[1].contains("{\\textcolor{transparent}{\\textcolor{transparent}{1 }\\over"),
        "{}",
        logs[1]
    );
}
