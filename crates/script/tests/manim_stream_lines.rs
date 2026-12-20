//! StreamLines, AnimatedStreamLines and the scene clock (frame_time,
//! always_rotate): flow drawn from the time being shown.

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
fn stream_lines_follow_the_field_from_a_grid() {
    let logs = run(r#"
        -- Rotation: every line is an arc around the origin.
        local rot = function(p) return m.vec(-p[2], p[1], 0) end
        local lines = m.StreamLines(rot, {
          virtual_time = math.pi / 2, n_anchors_per_line = 11, dt = 0.001,
          start_points_generator_config = { x_min = 1, x_max = 2, y_min = 0, y_max = 0, delta_x = 1, delta_y = 1, noise_factor = 0 },
        })
        local first = lines[1]
        local n = #first.points / 3
        print(lines:len(), n, string.format("%.2f %.2f", math.abs(first.points[3 * n - 2]), first.points[3 * n - 1]))
        -- Escaping lines stop: no repeated tail.
        local out = m.StreamLines(function(p) return m.vec(p[1] ^ 3, 0, 0) end, {
          virtual_time = 5, start_points_generator = function() return { m.vec(1, 0, 0) } end,
        })
        local p = out[1].points
        print(out:len(), p[#p - 2] ~= p[#p - 5])
        -- A custom generator and plain colour.
        local plain = m.StreamLines(rot, { color_lines_by_magnitude = false, color = m.YELLOW,
          start_points_generator = function() return { m.vec(1, 0, 0), m.vec(0, 0, 0) } end })
        print(plain:len())
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "2\t11\t0.00 1.00");
    assert_eq!(logs[1], "1\ttrue");
    // The start point at the origin does not move and gives no line.
    assert_eq!(logs[2], "1");
}

#[test]
fn animated_stream_lines_flash_along_lines_from_when_added() {
    let logs = run(r#"
        local scene = m.Scene()
        local lines = m.StreamLines(function(p) return m.vec(1, 0, 0) end, {
          virtual_time = 4, n_anchors_per_line = 81, start_points_generator = function() return { m.vec(0, 0, 0) } end,
        })
        scene:wait(10)
        local anim = m.AnimatedStreamLines(lines, { lag_range = 0, run_time = 4, time_width = 0.5 })
        scene:add(anim)
        scene:wait(2)
        local function head(t)
          return scene:evaluate(t, function()
            local built = anim.builder()
            if built:len() == 0 then return 'none' end
            local pts = built[1].points
            return string.format('%.2f', pts[#pts - 2])
          end)
        end
        -- Added at 10: halfway through the first flash at 12 the window's head
        -- is at alpha (1 + w) = 0.75 of the 4-unit line.
        print(anim.start_time, head(12), head(10), head(16))
        scene:play(anim:fade_out())
        print(scene:evaluate(13.5, function() return anim.builder():len() end))
        -- Thinning: two tapering pieces per line.
        local thin = m.AnimatedStreamLines(lines, { lag_range = 0, line_anim_class = 'ShowPassingFlashWithThinningStrokeWidth' })
        scene:add(thin)
        scene:wait(2)
        print(scene:evaluate(scene.time - 1, function() return thin.builder():len() end))
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "10\t3.00\tnone\t3.00");
    assert_eq!(logs[1], "0");
    assert_eq!(logs[2], "2");
}

#[test]
fn always_rotate_turns_a_copy_with_the_scene_clock() {
    let logs = run(r#"
        local scene = m.Scene()
        scene:wait(1)
        local line = m.Line(m.vec(0, 0, 0), m.vec(1, 0, 0))
        local spinning = m.always_rotate(line, { rate = math.pi / 2, about_point = m.ORIGIN })
        scene:add(spinning)
        scene:wait(2)
        local e = scene:evaluate(2, function() return spinning.builder():get_end() end)
        print(string.format('%.2f %.2f', e[1], e[2]), m.frame_time() == nil)
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "0.00 1.00\ttrue");
}

#[test]
fn redrawn_leaves_draw_their_own_backing_first() {
    let logs = run(r#"
        local scene = m.Scene()
        local label = m.always_redraw(function()
          local d = m.DecimalNumber(1.5)
          d:add_background_rectangle()
          return d
        end)
        scene:add(label)
        scene:wait(1)
        -- A pass that records what is drawn, in order.
        local order = {}
        local pass = setmetatable({}, { __index = function(_, name)
          return function()
            if name == 'polygon' or name == 'text' then order[#order + 1] = name end
          end
        end })
        scene:draw(pass, 0.5)
        print(table.concat(order, ' '))
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "polygon text");
}

#[test]
fn manimgl_keywords_stop_lines_by_length() {
    let logs = run(r#"
        local scene = m.Scene()
        -- Unit speed to the right: lines stop past arc_len (2.02), 10 points.
        local lines = m.StreamLines(function(p) return m.vec(1, 0, 0) end, {
          x_range = { 0, 1, 1 }, y_range = { 0, 0, 1 }, step_multiple = 1, noise_factor = 0,
          arc_len = 2.02, n_samples_per_line = 10, color_by_magnitude = false, stroke_opacity = 0.5,
        })
        local first = lines[1]
        local n = #first.points / 3
        print(lines:len(), n, string.format('%.2f %.2f', first.points[3 * n - 2] - first.points[1], first.duration),
          first.stroke_opacity)
        -- Each line flashes over its own duration.
        local anim = m.AnimatedStreamLines(lines, { lag_range = 0, time_width = 0.5, start_time = 0 })
        print(anim.by_duration)
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "2\t10\t2.05 2.05\t0.5");
    assert_eq!(logs[1], "true");
}
