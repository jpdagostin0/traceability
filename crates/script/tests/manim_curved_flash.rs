//! Passing flashes, cylinders and surface meshes (from the gauss integral port).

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
fn flash_around_runs_and_is_gone_after() {
    let logs = run(r#"
        local scene = m.Scene()
        local sq = m.Square({ side_length = 2 })
        scene:add(sq)
        local before = #scene.mobjects
        scene:play(m.FlashAround(sq, { run_time = 2 }))
        print(#scene.mobjects == before, scene.time)
        scene:play(m.ShowPassingFlash(m.Line({ -3, 0, 0 }, { 3, 0, 0 }), { time_width = 0.5 }))
        print(#scene.mobjects == before)
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "true\t2");
    assert_eq!(logs[1], "true");
}

#[test]
fn cylinders_take_radius_height_and_depth() {
    let logs = run(r#"
        local c = m.Cylinder({ radius = 0.5, height = 3 })
        print(string.format('%.2f %.2f %.2f', c:get_width(), c:get_height(), c:get_depth()))
        c:set_depth(1, true)
        print(string.format('%.2f %.2f', c:get_width(), c:get_depth()))
        c:set_width(2)
        print(string.format('%.2f %.2f', c:get_width(), c:get_depth()))
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "1.00 1.00 3.00");
    assert_eq!(logs[1], "1.00 1.00");
    // Uniform, as in manim: depth scales too.
    assert_eq!(logs[2], "2.00 2.00");
}

#[test]
fn surface_mesh_follows_the_surface() {
    let logs = run(r#"
        local s = m.Surface(function(u, v) return { u, v, u * v } end,
          { u_range = { 0, 1 }, v_range = { 0, 1 }, resolution = { 20, 20 } })
        local mesh = m.SurfaceMesh(s, { resolution = { 5, 3 } })
        print(mesh:len())
        local last = mesh[mesh:len()]
        print(string.format('%.2f', last:get_end()[3]))
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "8");
    // The last v line is v = 1, ending at u = 1: z = 1.
    assert_eq!(logs[1], "1.00");
}

#[test]
fn curved_arrows_bend_the_right_way() {
    let logs = run(r#"
        local a = m.CurvedArrow({ -1, 0, 0 }, { 1, 0, 0 }, { angle = math.pi / 2, buff = 0 })
        local mid = a:point_from_proportion(0.5)
        print(string.format('%.2f %.2f', mid[1], mid[2]))
        print(a.tip ~= nil)
        function pipeline.draw() end
    "#);
    // Counterclockwise from the left end: under the chord.
    assert_eq!(logs[0], "0.00 -0.41");
    assert_eq!(logs[1], "true");
}
