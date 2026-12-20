//! ChangeDecimalToValue (change_decimal_to_value.lua).

use pipeline_script::Runtime;

/// Loads `body` (with `m` the manim module) and returns what it printed.
fn run(body: &str) -> Vec<String> {
    let mut runtime = Runtime::new();
    let source = format!("local m = require 'manim'\n{body}");
    runtime
        .load(&source)
        .unwrap_or_else(|e| panic!("{e}\n{source}"));
    runtime.take_logs()
}

#[test]
fn decimals_count_to_their_value() {
    let logs = run(r#"
        local scene = m.Scene()
        local d = m.DecimalNumber(1)
        scene:add(d)
        scene:play(m.ChangeDecimalToValue(d, 3, { run_time = 2, rate_func = m.linear }))
        print(d.value)
        scene:install()
    "#);
    assert_eq!(logs[0], "3");
}
