//! manim's `OldTex("2^", "t")`: a part ending in `^` or `_` takes the next
//! part as its script.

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
        logs[0].contains(r"\textcolor{transparent}{2}")
            && logs[0].contains(r"^{\textcolor{currentColor}{t}}"),
        "{}",
        logs[0]
    );
    assert!(
        !logs[0].contains("^ ") && !logs[0].contains("^$"),
        "{}",
        logs[0]
    );
    assert!(
        logs[1].contains(r"{2} ^{\textcolor{currentColor}{t}"),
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
