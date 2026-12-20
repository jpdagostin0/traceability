//! ArcBetweenPoints, CurvedArrow and CurvedDoubleArrow (with manim
//! `Arrow(path_arc = ...)`'s buff and mobject ends).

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
fn arc_between_points_bends_like_manim() {
    let logs = run(r#"
        local arc = m.ArcBetweenPoints(m.LEFT, m.RIGHT, { angle = math.pi / 2 })
        local s, e = arc:get_start(), arc:get_end()
        print(string.format('%.2f %.2f %.2f %.2f', s[1], s[2], e[1], e[2]))
        -- Counterclockwise from LEFT to RIGHT passes below the chord.
        local lo, hi = arc:get_bounds()
        print(string.format('%.2f %.2f', lo[2], hi[2]))
        local flat = m.ArcBetweenPoints(m.LEFT, m.RIGHT, { angle = 0 })
        print(string.format('%.2f', flat:get_height()))
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "-1.00 0.00 1.00 0.00");
    assert_eq!(logs[1], "-0.41 0.00");
    assert_eq!(logs[2], "0.00");
}

#[test]
fn curved_arrows_end_in_tips() {
    let logs = run(r#"
        local a = m.CurvedArrow(m.LEFT * 2, m.RIGHT * 2, { angle = -math.pi / 3, color = m.YELLOW })
        print(a:len(), a.arc ~= nil, a.tip ~= nil)
        local tip = a.tip:get_end()
        print(string.format('%.2f %.2f', tip[1], tip[2]))
        local d = m.CurvedDoubleArrow(m.LEFT, m.RIGHT)
        local first = d.tips[1]:get_end()
        print(d:len(), string.format('%.2f', first[1]))
        local scene = m.Scene()
        scene:play(m.Create(a))
        scene:install()
    "#);
    assert_eq!(logs[0], "2\ttrue\ttrue");
    assert_eq!(logs[1], "2.00 0.00");
    assert_eq!(logs[2], "3\t-1.00");
}

#[test]
fn curved_arrow_buff_and_mobject_ends() {
    let logs = run(r#"
        local a = m.CurvedArrow(m.LEFT, m.RIGHT, { angle = math.pi / 2, buff = 0.25 })
        local s = a.arc:get_start()
        print(string.format('%.2f %.2f', m.norm(s - m.LEFT), m.norm(a.tip:get_end() - m.RIGHT)))
        local box = m.Square({ side_length = 2 }):shift(m.RIGHT * 3)
        local b = m.CurvedArrow(m.ORIGIN, box, { angle = 0 })
        print(string.format('%.2f %.2f', b.tip:get_end()[1], b.tip:get_end()[2]))
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "0.25 0.25");
    assert_eq!(logs[1], "2.00 0.00");
}
