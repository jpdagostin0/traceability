//! Rate functions of older manim: running_start and the 2017 sigmoid smooth.

use pipeline_script::Runtime;

fn run(body: &str) -> (Runtime, Vec<String>) {
    let mut runtime = Runtime::new();
    let source = format!("local m = require 'manim'\n{body}");
    runtime
        .load(&source)
        .unwrap_or_else(|e| panic!("{e}\n{source}"));
    let logs = runtime.take_logs();
    (runtime, logs)
}

#[test]
fn running_start_pulls_back_then_arrives() {
    let (_, logs) = run(r#"
        print(m.running_start(0), m.running_start(1), m.running_start(0.2) < 0)
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "0\t1\ttrue");
}
