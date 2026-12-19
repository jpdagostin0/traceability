//! Layout helpers and stand-ins added for the Essence of Calculus chapter 4
//! port: shift_onto_screen, space_out_submobjects, GraphScene's vertical
//! lines, the laptop, PiCreatureSays, and updaters ending where their rate
//! function ends.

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
fn shift_onto_screen_and_space_out() {
    let logs = run(r#"
        local sq = m.Square({ side_length = 1 }):move_to(m.vec(8, -5, 0))
        sq:shift_onto_screen()
        local c = sq:get_center()
        print(string.format('%.2f %.2f', c[1], c[2]))
        local inside = m.Square({ side_length = 1 })
        inside:shift_onto_screen()
        print(inside:get_center()[1])
        local g = m.VGroup(m.Square({ side_length = 1 }), m.Square({ side_length = 1 }):shift(m.RIGHT * 2))
        g:space_out_submobjects(2)
        print(string.format('%.2f %.2f %.2f', g[1]:get_width(), g[1]:get_center()[1], g[2]:get_center()[1]))
        function pipeline.draw() end
    "#);
    // The frame is 14.22 x 8: the square's right edge lands 0.5 inside.
    assert_eq!(logs[0], "6.11 -3.00");
    assert_eq!(logs[1], "0");
    assert_eq!(logs[2], "1.00 -1.00 3.00");
}

#[test]
fn vertical_lines_reach_the_graph() {
    let logs = run(r#"
        local axes = m.GraphAxes({ x_min = -1, x_max = 4, y_max = 3 })
        local graph = axes:get_graph(function(x) return x * x / 4 end, { x_range = { -1, 4 } })
        local lines = axes:get_vertical_lines_to_graph(graph, { x_min = 0, x_max = 2, num_lines = 5 })
        print(lines:len())
        local last = lines[5]
        local tx, ty = axes:point_to_coords(last:get_end())
        local _, by = axes:point_to_coords(last:get_start())
        print(string.format('%.2f %.2f %.2f', tx, ty, by))
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "5");
    assert_eq!(logs[1], "2.00 1.00 0.00");
}

#[test]
fn laptop_and_lone_creature_bubbles() {
    let logs = run(r#"
        local scene = m.Scene()
        local laptop = m.Laptop({ width = 2 })
        print(laptop.screen ~= nil, laptop:get_width() > 2)
        local morty = m.Mortimer()
        scene:add(morty)
        local says, bubble = m.PiCreatureSays(morty, 'Hello')
        scene:play(says)
        print(morty.bubble == bubble, scene:duration())
        scene:play(m.RemovePiCreatureBubble(morty))
        print(morty.bubble == nil, scene:duration())
        scene:install()
    "#);
    assert_eq!(logs[0], "true\ttrue");
    assert_eq!(logs[1], "true\t1.5");
    assert_eq!(logs[2], "true\t2.5");
}

#[test]
fn sections_while_skipping_are_dropped() {
    let logs = run(r#"
        local scene = m.Scene()
        scene:section('a', { source = 0 })
        scene:wait(2)
        scene:force_skipping()
        scene:section('replayed', { source = 100 })
        scene:revert_to_original_skipping_status()
        scene:section('b', { source = 5 })
        print(#scene.sections, scene.sections[2].name, scene:duration())
        scene:install()
    "#);
    assert_eq!(logs[0], "2\tb\t5");
}

#[test]
fn updaters_end_where_the_rate_function_ends() {
    let logs = run(r#"
        local scene = m.Scene()
        local dot = m.Dot(m.ORIGIN)
        scene:add(dot)
        scene:play(m.UpdateFromAlphaFunc(dot, function(d, a) d:move_to(m.RIGHT * (2 * a)) end,
          { rate_func = m.there_and_back }))
        print(dot:get_center()[1])
        scene:play(m.UpdateFromAlphaFunc(dot, function(d, a) d:move_to(m.RIGHT * (2 * a)) end))
        print(dot:get_center()[1])
        scene:install()
    "#);
    assert_eq!(logs[0], "0");
    assert_eq!(logs[1], "2");
}
