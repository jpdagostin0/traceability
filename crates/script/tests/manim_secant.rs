//! GraphScene's secant slope groups (labels, the animated dx change,
//! vertical lines to a graph), lone pi creatures' speech bubbles, image
//! stand-in cards and turning a zoomed display off again.

use pipeline_script::Runtime;

/// Loads `body` (with `m` the manim module) and returns what it printed.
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
fn secant_slope_groups_label_their_legs_and_shrink() {
    let (_, logs) = run(r#"
        local scene = m.Scene()
        local axes = m.GraphAxes({ x_min = 0, x_max = 10, y_min = 0, y_max = 10 })
        local graph = axes:get_graph(function(x) return x * x / 4 end)
        local g = axes:get_secant_slope_group(2, graph, { dx = 2, dx_label = 'dx', df_label = 'df',
          dx_line_color = m.GREEN, df_line_color = m.YELLOW, secant_line_color = m.MAROON_B })
        print(g:len(), g.dx_label ~= nil, g.secant_line ~= nil)
        -- dx label under the dx leg, df label right of the df leg.
        print(g.dx_label:get_top()[2] < g.dx_line:get_bottom()[2], g.df_label:get_left()[1] > g.df_line:get_right()[1])
        print(string.format('%.3f', g.dx_line:get_width()))
        scene:add(g)
        axes:animate_secant_slope_group_change(scene, g, { target_dx = 0.5, run_time = 2 })
        print(string.format('%.3f', g.dx_line:get_width()), g.secant_dx, scene:duration())
        local v = axes:get_vertical_line_to_graph(4, graph, { line_class = m.DashedLine, color = m.RED })
        print(string.format('%.3f', v:get_height()), v.dash_length ~= nil)
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "5\ttrue\ttrue");
    assert_eq!(logs[1], "true\ttrue");
    assert_eq!(logs[2], "1.800");
    assert_eq!(logs[3], "0.450\t0.5\t2");
    // y = 4 on a 6-unit axis of 10.
    assert_eq!(logs[4], "2.400\ttrue");
}

#[test]
fn lone_creatures_say_things_and_images_are_cards() {
    let (_, logs) = run(r#"
        local scene = m.ZoomedScene()
        local morty = m.Mortimer():to_corner(m.DL)
        scene:add(morty)
        scene:play(m.PiCreatureSays(morty, 'Try $x = 1$', { target_mode = 'hooray' }))
        print(morty.bubble ~= nil, morty.mode, scene:duration())
        scene:play(m.RemovePiCreatureBubble(morty, { target_mode = 'pondering', look_at = m.UR }))
        print(morty.bubble == nil, morty.mode, scene:duration())
        local card = m.ImageMobject('Johann_Bernoulli2', { height = 3 })
        print(string.format('%.2f %.2f', card:get_height(), card:get_width()), card.label:get_width() < card.frame:get_width())
        scene:activate_zooming()
        local n = #scene.mobjects
        scene:deactivate_zooming()
        print(n - #scene.mobjects, scene.zoom_activated)
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "true\thooray\t1.5");
    assert_eq!(logs[1], "true\tpondering\t2.5");
    assert_eq!(logs[2], "3.00 2.40\ttrue");
    assert_eq!(logs[3], "2\tfalse");
}
