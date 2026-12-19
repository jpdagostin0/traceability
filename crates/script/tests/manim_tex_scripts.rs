//! TeX parts that end on a script mark (`'e^', 'x'`, `'\\lim_', '{h'`) and
//! big operators keeping their limits under them when coloured by part.

use pipeline_script::Runtime;

/// The lines `body` prints, run after `local m = require 'manim'`, with
/// spaces taken out (the TeX's separators).
fn run(body: &str) -> Vec<String> {
    let mut runtime = Runtime::new();
    let source = format!("local m = require 'manim'\n{body}\nfunction pipeline.draw() end");
    runtime
        .load(&source)
        .unwrap_or_else(|e| panic!("{e}\n{source}"));
    runtime
        .take_logs()
        .into_iter()
        .map(|line| line.replace(' ', ""))
        .collect()
}

#[test]
fn parts_ending_on_a_script_mark_leave_it_to_the_next_part() {
    let logs = run(r#"
        local t = m.Tex('{e^{', 'x', '+', 'h}', '-', 'e^', 'x', '\\over \\,', 'h}')
        print(t[6].text)
        local lim = m.Tex('\\lim_', '{dx', ' \\to 0}')
        print(lim[1].text)
    "#);
    // No colour group ends on `^`; the mark's argument is braced.
    assert!(!logs[0].contains("e^}"), "{}", logs[0]);
    assert!(
        logs[0].contains(r"\textcolor{currentColor}{e}^{\textcolor{transparent}{x}}"),
        "{}",
        logs[0]
    );
    assert!(
        logs[0].contains(r"\textcolor{transparent}{e}^{\textcolor{transparent}{x}"),
        "{}",
        logs[0]
    );
    assert!(
        logs[1].contains(r"\mathop{\textcolor{currentColor}{\lim}}\limits_{\textcolor{transparent}{dx}"),
        "{}",
        logs[1]
    );
}

#[test]
fn coloured_limits_stay_under_their_operator() {
    let logs = run(r#"
        local lim = m.Tex('\\lim', '_{h', '\\to 0}', 'f(h)')
        print(lim[3].text)
        local sum = m.Tex('\\sum', '_{n=0}', '^\\infty', 'a_n')
        print(sum[1].text)
    "#);
    // The subscript holds h and the arrow, not an empty group.
    assert!(
        logs[0].contains(
            r"\mathop{\textcolor{transparent}{\lim}}\limits_{\textcolor{transparent}{h}\textcolor{currentColor}{\to0}}"
        ),
        "{}",
        logs[0]
    );
    assert!(
        logs[1].contains(r"\mathop{\textcolor{currentColor}{\sum}}\limits_"),
        "{}",
        logs[1]
    );
}
