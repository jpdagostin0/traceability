//! manim's TeX in parts: `m.Tex` / `m.TexText` with several strings, part
//! lookup and colouring, and line breaks.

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
fn several_strings_make_parts_laid_out_in_order() {
    let logs = run(r#"
        local area = m.Tex('\\text{Area}', '=', '\\pi', 'R', '^2')
        print(area:len(), area.kind, area[1].kind, area[4].tex_string)
        local x = {}
        for i = 1, area:len() do x[i] = area[i]:get_center()[1] end
        print(x[1] < x[2] and x[2] < x[3] and x[3] < x[4] and x[4] < x[5])
        -- Each part draws the whole expression with the others transparent.
        print(area[3].text)
        -- The group is centred like a single Tex.
        print(string.format('%.6f', area:get_center()[1]))
    "#);
    assert_eq!(logs[0], "5\tgroup\ttext\tR");
    assert_eq!(logs[1], "true");
    assert!(
        logs[2].contains(r"\textcolor{currentColor}{\pi}")
            && logs[2].contains(r"\textcolor{transparent}{\text{Area}}")
            && logs[2].contains(r"^{\textcolor{transparent}{2}}"),
        "{}",
        logs[2]
    );
    assert_eq!(logs[3], "0.000000");
}

#[test]
fn parts_are_found_and_coloured_by_their_tex() {
    let logs = run(r#"
        local t = m.Tex('2\\pi', 'r', '\\,dr')
        t:set_color_by_tex('r', m.YELLOW, { substring = false })
        print(t:get_part_by_tex('r', { substring = false }) == t[2], t:get_part_by_tex('pi') == t[1])
        print(t[2].fill_color[3] ~= t[1].fill_color[3], t[3].fill_color[3] == t[1].fill_color[3])
        print(t:get_parts_by_tex('r'):len())
        local w = m.TexText('Values of ', '$r$', { tex_to_color_map = { ['$r$'] = m.YELLOW } })
        print(w:len(), w[2].tex_string)
        local mapped = m.Tex('A(x) = x^2', { tex_to_color_map = { ['x^2'] = m.BLUE } })
        print(mapped:len(), mapped[1].tex_string, mapped[2].tex_string)
    "#);
    assert_eq!(logs[0], "true\ttrue");
    assert_eq!(logs[1], "true\ttrue");
    assert_eq!(logs[2], "2");
    assert_eq!(logs[3], "2\t$r$");
    assert_eq!(logs[4], "2\tA(x) = \tx^2");
}

#[test]
fn line_breaks_stack_text_and_align_tex() {
    let logs = run(r#"
        local words = m.TexText('Welcome to \\\\ Essence of calculus')
        print(words.kind, words[1].text:find('gathered', 1, true) ~= nil)
        local f = m.Tex('\\text{Area}', '&= \\frac{1}{2}', 'b', '\\\\ &=', '\\pi R^2')
        print(f:len(), f[2].text:find('aligned', 1, true) ~= nil)
        local spaced = m.TexText('Move forward with', 'the', { arg_separator = ' ' })
        print(spaced[2].text:find('\\text{ }', 1, true) ~= nil, spaced[2].text:find('\t', 1, true) == nil)
        -- A single string stays one text mobject.
        print(m.Tex('x^2').kind, m.TexText('plain').kind)
    "#);
    assert_eq!(logs[0], "group\ttrue");
    assert_eq!(logs[1], "5\ttrue");
    assert_eq!(logs[2], "true\ttrue");
    assert_eq!(logs[3], "text\ttext");
}
