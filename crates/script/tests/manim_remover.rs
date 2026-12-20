//! `remover = true` on any animation: its mobject leaves the scene when the
//! play ends (manim's `remover=True`), also inside an AnimationGroup.

use pipeline_script::Runtime;

fn logs(body: &str) -> Vec<String> {
    let mut runtime = Runtime::new();
    let source = format!("local m = require 'manim'\n{body}\nfunction pipeline.draw() end");
    runtime
        .load(&source)
        .unwrap_or_else(|e| panic!("{e}\n{source}"));
    runtime.take_logs()
}

#[test]
fn remover_takes_the_mobject_out_after_the_play() {
    let logs = logs(
        r#"
        local scene = m.Scene()
        local a, b = m.Square(), m.Circle()
        scene:add(a)
        scene:play(m.GrowFromCenter(b, { remover = true }), m.Transform(a:copy(), m.Dot(), { remover = true }))
        print(#scene.mobjects, scene:duration())
        scene:play(m.AnimationGroup(m.FadeIn(m.Circle(), { remover = true }), m.FadeIn(m.Square())))
        print(#scene.mobjects)
        "#,
    );
    assert_eq!(logs, ["1\t1", "2"]);
}
