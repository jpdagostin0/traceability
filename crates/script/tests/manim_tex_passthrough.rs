//! TeX the manim port passes through intact: environments (`bmatrix`) whose
//! rows and columns are not the expression's line breaks and alignment, and
//! text-mode macros (`\textcolor`) in TexText.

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
fn environments_keep_their_rows_and_columns() {
    let logs = run(r#"
        local t = m.Tex('A = \\begin{bmatrix} 1 & 2 \\\\ 3 & 4 \\end{bmatrix}')
        local text = t[1].text
        print(#t.submobjects, text:find('aligned', 1, true) == nil, text:find('gathered', 1, true) == nil)
        print(text:find('\\begin{bmatrix} 1 & 2 \\\\ 3 & 4 \\end{bmatrix}', 1, true) ~= nil)
        -- A line break outside the environment still breaks the expression.
        local two = m.Tex('x \\\\ \\left[\\begin{array}{c} 1 \\\\ 2 \\end{array}\\right]')
        print(two[1].text:find('\\begin{gathered}', 1, true) ~= nil, two[1].text:find('\\begin{array}{c} 1 \\\\ 2', 1, true) ~= nil)
    "#);
    assert_eq!(logs[0], "1\ttrue\ttrue");
    assert_eq!(logs[1], "true");
    assert_eq!(logs[2], "true\ttrue");
}

#[test]
fn tex_text_keeps_text_macros() {
    let logs = run(r#"
        local t = m.TexText('Area \\textcolor{yellow}{grows} by 50% \\textbf{here}')
        print(t.text:find('\\textcolor{yellow}{grows}', 1, true) ~= nil, t.text:find('textbackslash', 1, true) == nil)
        print(t.text:find('50\\%', 1, true) ~= nil, t.text:find('\\textbf{here}', 1, true) ~= nil)
        local plain = m.TexText('a \\foo b')
        print(plain.text)
        local parts = m.TexText('Det is', '\\textcolor{red}{negative}', { arg_separator = ' ' })
        print(parts[2].text:find('\\textcolor{red}{negative}', 1, true) ~= nil)
        print(m.TexText('\\textcolor{#58C4DD}{O}DEs {\\color{#FF0000} x}').text)
    "#);
    assert_eq!(logs[0], "true\ttrue");
    assert_eq!(logs[1], "true\ttrue");
    assert_eq!(logs[2], "$\\text{a $\\backslash$foo b}$");
    assert_eq!(logs[3], "true");
    assert_eq!(logs[4], "$\\text{\\textcolor{#58C4DD}{O}DEs \\{\\color{#FF0000} x\\}}$");
}

#[test]
fn hidden_parts_hide_their_own_colours() {
    let logs = run(r#"
        local t = m.Tex('a', '\\textcolor{#FF0000}{b}', '{\\color{blue} c}')
        print(t[1].text:find('#FF0000', 1, true) == nil, t[1].text:find('blue', 1, true) == nil)
        print(t[2].text:find('\\textcolor{#FF0000}{b}', 1, true) ~= nil, t[3].text:find('\\color{blue}', 1, true) ~= nil)
    "#);
    assert_eq!(logs[0], "true\ttrue");
    assert_eq!(logs[1], "true\ttrue");
}

/// LaTeX text mode: `\dots`, accents and spaces are TeX, a part that is
/// only a space keeps it ("Compute the matrix e^{At}", not "matrixe^{At}").
#[test]
fn tex_text_is_latex_text_mode() {
    let logs = run(r#"
        print(m.TexText('\\dots').text)
        print(m.TexText([[Schr\"odinger, L'H\^{o}pital, a\,b]]).text)
        local t = m.TexText('Compute the', ' ', '$e^{At}$')
        print(t[3].text:find('}\\ \\textcolor', 1, true) ~= nil)
    "#);
    assert_eq!(logs[0], "$\\text{\\ldots{}}$");
    assert_eq!(logs[1], "$\\text{Schr\\\"odinger, L'H\\^{o}pital, a\\,b}$");
    assert_eq!(logs[2], "true");
}
