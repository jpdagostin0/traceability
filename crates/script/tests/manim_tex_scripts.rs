//! TeX parts that end on a script mark (manim's `OldTex("2^", "t")`,
//! `'\\lim_', '{h'`) take the next part as the script, and big operators
//! keep their limits under them when coloured by part.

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
        logs[1].contains(
            r"\mathop{\textcolor{currentColor}{\lim}}\limits_{\textcolor{transparent}{dx}"
        ),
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

#[test]
fn a_trailing_caret_takes_the_next_part_as_its_script() {
    let logs = run(r#"
        local a = m.Tex('M(t) = ', '2^', 't')
        print(a[3].text)
        local b = m.Tex('{ {2^', '{t', '+', 'dt}', '-', '2^', 't}', '\\over \\,', 'dt}')
        print(b[2].text)
        local c = m.Tex('x_', 'n', '^', '2')
        print(c[1].text)
    "#);
    assert!(
        logs[0].contains(r"\textcolor{transparent}{2}^{\textcolor{currentColor}{t}}"),
        "{}",
        logs[0]
    );
    assert!(!logs[0].contains("^$"), "{}", logs[0]);
    assert!(
        logs[1].contains(r"{2}^{\textcolor{currentColor}{t}"),
        "{}",
        logs[1]
    );
    assert!(
        logs[2].contains(r"_{\textcolor{transparent}{n}}")
            && logs[2].contains(r"^{\textcolor{transparent}{2}}"),
        "{}",
        logs[2]
    );
}

#[test]
fn tex_typesets_in_display_style_on_request() {
    let logs = run(r#"
        local one = m.Tex('\\frac{1}{2}', { display = true })
        local parts = m.Tex('{1', '\\over', '2}', { display = true })
        local plain = m.Tex('{1', '\\over', '2}')
        print(one.text:find('^%$\\displaystyle ') ~= nil, parts[1].text:find('^%$\\displaystyle ') ~= nil,
          plain[1].text:find('displaystyle') == nil)
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "true\ttrue\ttrue");
}
