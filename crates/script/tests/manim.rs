//! The built-in `manim` library: rate functions, scene timing, and the
//! state of mobjects at any time under Create, Transform and ApplyMatrix.

use pipeline_script::config::ParamValue;
use pipeline_script::{Frame, Runtime};

/// Loads `body` after `local m = require 'manim'` and returns the runtime
/// and the lines it printed while loading.
fn load(body: &str) -> (Runtime, Vec<String>) {
    let mut runtime = Runtime::new();
    let source = format!(
        "local m = require 'manim'\n{body}\nif not pipeline.draw then function pipeline.draw() end end"
    );
    runtime
        .load(&source)
        .unwrap_or_else(|e| panic!("{e}\n{source}"));
    let logs = runtime.take_logs();
    (runtime, logs)
}

fn numbers(line: &str) -> Vec<f64> {
    line.split_whitespace()
        .map(|n| n.parse().unwrap_or_else(|_| panic!("{line}")))
        .collect()
}

fn close(a: f64, b: f64) -> bool {
    (a - b).abs() < 1e-9
}

fn bounds(frame: &Frame) -> ([f32; 3], [f32; 3]) {
    frame.drawing.positions.iter().fold(
        ([f32::INFINITY; 3], [f32::NEG_INFINITY; 3]),
        |(lo, hi), p| {
            (
                std::array::from_fn(|i| lo[i].min(p[i])),
                std::array::from_fn(|i| hi[i].max(p[i])),
            )
        },
    )
}

#[test]
fn rate_functions_match_manim() {
    let (_, logs) = load(
        "for _, t in ipairs({ 0, 0.25, 0.5, 1 }) do
           print(m.linear(t), m.smooth(t), m.there_and_back(t), m.rush_into(t), m.rush_from(t),
             m.double_smooth(t))
         end",
    );
    let rows: Vec<Vec<f64>> = logs.iter().map(|l| numbers(l)).collect();
    // smooth(t) = t^3 (10 s^2 + 5 s t + t^2), s = 1 - t
    let smooth = |t: f64| {
        let s = 1.0 - t;
        t * t * t * (10.0 * s * s + 5.0 * s * t + t * t)
    };
    for (row, t) in rows.iter().zip([0.0, 0.25, 0.5, 1.0]) {
        assert!(close(row[0], t));
        assert!(close(row[1], smooth(t)));
        let back = if t < 0.5 { 2.0 * t } else { 2.0 - 2.0 * t };
        assert!(close(row[2], smooth(back)));
        assert!(close(row[3], 2.0 * smooth(t / 2.0)));
        assert!(close(row[4], 2.0 * smooth((t + 1.0) / 2.0) - 1.0));
    }
    assert!(close(rows[2][1], 0.5) && close(rows[2][2], 1.0) && close(rows[2][5], 0.5));
}

#[test]
fn colours_follow_manim() {
    let (_, logs) = load(
        "print(m.BLUE == 0x58C4DD, m.BLUE_E == 0x1C758A, m.YELLOW == 0xFFFF00, m.GRAY == m.GREY)
         print(string.format('%06x', m.interpolate_color(m.BLACK, m.WHITE, 0.5)))",
    );
    assert_eq!(logs, ["true\ttrue\ttrue\ttrue", "808080"]);
}

#[test]
fn scene_time_adds_up_plays_and_waits() {
    let (runtime, logs) = load(
        "local scene = m.Scene()
         local d = m.Dot()
         scene:play(m.FadeIn(d))
         scene:play(m.Create(m.Circle()), m.FadeOut(d), { run_time = 2.5 })
         scene:wait(0.5)
         scene:play(m.AnimationGroup(m.Create(m.Square(), { run_time = 1 }),
           m.Create(m.Square(), { run_time = 1 }), { lag_ratio = 0.5 }))
         print(scene:duration())
         scene:install()",
    );
    assert_eq!(logs, ["5.5"]);
    let config = &runtime.info().unwrap().config;
    assert_eq!(config.duration, 5.5);
    assert!(!config.looping);
    assert_eq!(
        config.view.projection,
        pipeline_script::config::Projection::Orthographic
    );
    // One key: the 8 unit tall front view.
    assert_eq!(config.camera.len(), 1);
    let key = config.camera[0];
    let height = 2.0 * key.radius * (std::f64::consts::PI / 8.0).tan();
    assert!((height - 8.0).abs() < 1e-9 && key.yaw == 0.0 && key.pitch == 0.0);
}

#[test]
fn create_draws_a_line_progressively() {
    let (mut runtime, _) = load(
        "local scene = m.Scene()
         scene:play(m.Create(m.Line({ 0, 0, 0 }, { 4, 0, 0 })), { rate_func = m.linear, run_time = 2 })
         scene:wait(1)
         scene:install()",
    );
    for (time, end) in [(0.5, 1.0), (1.0, 2.0), (1.5, 3.0), (2.5, 4.0)] {
        let frame = runtime.frame(time).unwrap();
        let (lo, hi) = bounds(frame);
        assert!((lo[0] - 0.0).abs() < 1e-4, "{time}: {lo:?}");
        assert!((hi[0] - end).abs() < 1e-4, "{time}: {hi:?}");
    }
}

#[test]
fn frames_do_not_depend_on_evaluation_order() {
    let (mut runtime, _) = load(
        "local scene = m.Scene()
         local s = m.Square()
         scene:play(m.Create(s))
         scene:play(m.Transform(s, m.Circle({ radius = 2 })))
         scene:play(s:animate():shift(m.RIGHT):set_color(m.GREEN))
         scene:play(m.FadeOut(s))
         scene:install()",
    );
    let times = [0.3, 1.7, 2.2, 0.9, 3.5, 1.2, 0.3, 2.2];
    let mut seen = std::collections::HashMap::new();
    for t in times {
        let frame = runtime.frame(t).unwrap();
        let mesh = (
            frame.drawing.positions.clone(),
            frame.drawing.colors.clone(),
        );
        let key = (t * 1000.0) as i64;
        if let Some(previous) = seen.get(&key) {
            assert_eq!(previous, &mesh, "t = {t}");
        }
        seen.insert(key, mesh);
    }
}

#[test]
fn transform_interpolates_square_to_circle() {
    let (mut runtime, _) = load(
        "local scene = m.Scene()
         local shape = m.Square({ side_length = 2 })
         scene:add(shape)
         scene:play(m.Transform(shape, m.Circle({ radius = 3 })), { rate_func = m.linear })
         scene:install()",
    );
    // Both start on the right going round anticlockwise, so half way the
    // square's upper right corner is half way to the circle's rightmost point.
    let width = |frame: &Frame| bounds(frame).1[0] as f64;
    assert!((width(runtime.frame(0.0).unwrap()) - 1.02).abs() < 0.05);
    let mid = width(runtime.frame(0.5).unwrap());
    assert!((mid - 2.02).abs() < 0.05, "{mid}");
    assert!((width(runtime.frame(1.0).unwrap()) - 3.02).abs() < 0.05);
}

#[test]
fn apply_matrix_moves_points_in_straight_lines() {
    let (_, logs) = load(
        "local scene = m.Scene()
         local v = m.Vector({ 1, 0 })
         scene:add(v)
         scene:wait(1)
         scene:play(m.ApplyMatrix({ { 1, 3 }, { -2, 0 } }, v), { run_time = 2 })
         for _, t in ipairs({ 0.5, 1, 2, 3, 4 }) do
           local p = scene:evaluate(t, function() return v:get_end() end)
           print(t, p[1], p[2])
         end
         -- After building, the mobject holds its final state.
         print(v:get_end()[1], v:get_end()[2])",
    );
    let rows: Vec<Vec<f64>> = logs.iter().map(|l| numbers(l)).collect();
    let smooth_half = 0.5;
    let expected = [
        (1.0, 0.0),
        (1.0, 0.0),
        (1.0, -2.0 * smooth_half),
        (1.0, -2.0),
        (1.0, -2.0),
    ];
    for (row, (x, y)) in rows.iter().zip(expected) {
        assert!(close(row[1], x) && close(row[2], y), "{row:?}");
    }
    assert_eq!(rows[5], [1.0, -2.0]);
}

#[test]
fn trackers_drive_redrawn_mobjects() {
    let (mut runtime, logs) = load(
        "local scene = m.Scene()
         local x = m.ValueTracker(0)
         local dot = m.always_redraw(function() return m.Dot({ x:get_value(), 0, 0 }) end)
         scene:add(dot)
         scene:wait(1)
         scene:play(m.ChangeValue(x, 4), { rate_func = m.linear, run_time = 2 })
         print(scene:evaluate(0.5, function() return x:get_value() end),
           scene:evaluate(2, function() return x:get_value() end))
         scene:install()",
    );
    assert_eq!(logs, ["0\t2"]);
    let centre = |t: f64, runtime: &mut Runtime| {
        let (lo, hi) = bounds(runtime.frame(t).unwrap());
        (lo[0] + hi[0]) / 2.0
    };
    assert!(centre(0.5, &mut runtime).abs() < 1e-4);
    assert!((centre(2.0, &mut runtime) - 2.0).abs() < 1e-4);
    assert!((centre(3.0, &mut runtime) - 4.0).abs() < 1e-4);
}

#[test]
fn parameters_drive_redrawn_mobjects() {
    let (mut runtime, logs) = load(
        "local scene = m.Scene()
         local x = scene:param('x', { label = 'Position', min = -4, max = 4, step = 0.5, default = 1 })
         local shown = m.Parameter('shown')
         local dot = m.always_redraw(function()
           return m.Dot({ shown:get_value() and x:get_value() or -x:get_value(), 0, 0 })
         end)
         scene:add(dot)
         scene:wait(2)
         print(x:get_value(), pcall(x.set_value, x, 2))
         function pipeline.conf(t) table.insert(t.params, { 'shown', default = true }) end
         scene:install()",
    );
    assert_eq!(logs.len(), 1);
    assert!(logs[0].starts_with("1\tfalse\t"), "{logs:?}");
    assert!(logs[0].contains("is set on the page"), "{logs:?}");
    let params = &runtime.info().unwrap().config.params;
    let names: Vec<_> = params
        .iter()
        .map(|p| (p.name.as_str(), p.label.as_str()))
        .collect();
    assert_eq!(names, [("x", "Position"), ("shown", "shown")]);
    let centre = |runtime: &mut Runtime| {
        let (lo, hi) = bounds(runtime.frame(1.0).unwrap());
        (lo[0] + hi[0]) / 2.0
    };
    assert!((centre(&mut runtime) - 1.0).abs() < 1e-4);
    runtime.set_params(vec![("x".into(), ParamValue::Number(3.0))]);
    assert!((centre(&mut runtime) - 3.0).abs() < 1e-4);
    runtime.set_params(vec![
        ("x".into(), ParamValue::Number(2.5)),
        ("shown".into(), ParamValue::Boolean(false)),
    ]);
    assert!((centre(&mut runtime) + 2.5).abs() < 1e-4);
}

#[test]
fn camera_moves_become_keyframes() {
    let (runtime, _) = load(
        "local scene = m.ThreeDScene()
         scene:set_camera_orientation({ phi = 60 * m.DEGREES, theta = -90 * m.DEGREES })
         scene:add(m.ThreeDAxes())
         scene:wait(1)
         scene:move_camera({ phi = 30 * m.DEGREES, theta = 0, run_time = 2 })
         scene:install()",
    );
    let config = &runtime.info().unwrap().config;
    assert_eq!(config.duration, 3.0);
    assert!(config.view.orbit);
    let at = |time: f64| pipeline_script::camera_path::pose_at(&config.camera, time).unwrap();
    use std::f64::consts::FRAC_PI_2;
    // theta = -90 degrees faces +y from -y: yaw 0; pitch = 90 - phi.
    let start = at(0.5);
    assert!(
        start.yaw.abs() < 1e-6 && (start.pitch - (FRAC_PI_2 - 60f64.to_radians())).abs() < 1e-6
    );
    let end = at(3.0);
    assert!((end.pitch - (FRAC_PI_2 - 30f64.to_radians())).abs() < 1e-6);
    // theta = 0 looks from +x: yaw 90 degrees.
    assert!((end.yaw - FRAC_PI_2).abs() < 1e-6, "{end:?}");
    let mid = at(2.0);
    assert!(mid.pitch > start.pitch && mid.pitch < end.pitch, "{mid:?}");
}

#[test]
fn project_files_shadow_the_built_in_library() {
    let mut runtime = Runtime::new();
    let mut files = pipeline_script::Files::new();
    files
        .insert("manim.lua", b"return { mine = true }".to_vec())
        .unwrap();
    runtime.set_files(files);
    runtime
        .load("assert(require('manim').mine) function pipeline.draw() end")
        .unwrap();
}

#[test]
fn the_wider_api_runs_across_a_timeline() {
    let (mut runtime, _) = load(
        "local scene = m.Scene()
         local plane = m.NumberPlane({ x_range = { -4, 4, 1 }, y_range = { -3, 3, 1 } })
         plane:prepare_for_nonlinear_transform()
         local axes = m.Axes({ x_range = { 0, 4, 1 }, y_range = { 0, 3, 1 }, include_numbers = true })
         local graph = axes:plot(function(x) return math.sqrt(x) end)
         local rects = axes:get_riemann_rectangles(graph, { dx = 0.5 })
         local area = axes:get_area_under_graph(graph, { x_range = { 1, 3 } })
         local square = m.Square():set_fill(m.BLUE, 0.5)
         local circle = m.Circle():shift(m.LEFT * 2)
         local group = m.VGroup(m.Dot(), m.Dot(), m.Dot()):arrange(m.RIGHT, 0.5)
         local brace = m.Brace(group, m.DOWN)
         local label = brace:get_text('three dots')
         local matrix = m.Matrix({ { 1, 2 }, { 3, 4 } }):to_corner(m.UR)
         local number = m.DecimalNumber(3.14159, { num_decimal_places = 3 }):next_to(matrix, m.DOWN)
         local box = m.SurroundingRectangle(number)
         local dashed = m.DashedLine(m.LEFT, m.RIGHT):shift(m.DOWN * 3)
         local ring = m.Annulus({ inner_radius = 0.3, outer_radius = 0.5 }):to_edge(m.LEFT)
         local hexagon = m.RegularPolygon(6):scale(0.5):to_edge(m.RIGHT)
         local arc = m.Arc({ angle = math.pi })
         local curve = m.ParametricCurve(function(t) return { math.cos(t), math.sin(2 * t) } end,
           { t_range = { 0, 2 * math.pi } })
         scene:play(m.Create(plane), m.Write(matrix))
         scene:play(m.ApplyPointwiseFunction(function(p)
           return m.vec(p[1] + 0.1 * math.sin(p[2]), p[2] + 0.1 * math.sin(p[1]), 0)
         end, plane))
         scene:play(m.FadeOut(plane), m.Create(axes), m.Create(graph))
         scene:play(m.LaggedStartMap(m.FadeIn, rects), m.DrawBorderThenFill(area))
         scene:play(m.Uncreate(rects), m.FadeOut(area), m.FadeOut(axes), m.FadeOut(graph))
         scene:play(m.GrowFromCenter(square), m.SpinInFromNothing(hexagon), m.GrowFromEdge(ring, m.LEFT))
         scene:play(m.ReplacementTransform(square, group), m.TransformFromCopy(circle, arc))
         scene:play(m.GrowFromCenter(brace), m.Write(label), m.Write(number), m.Create(box))
         scene:play(m.Rotate(hexagon, math.pi), m.Indicate(number), m.Flash(m.ORIGIN))
         scene:play(m.Succession(m.Create(dashed), m.Create(curve)), m.Wait(0.5))
         scene:play(m.UpdateFromAlphaFunc(ring, function(mob, a) mob:set_opacity(1 - a) end))
         scene:play(m.AnimationGroup(m.FadeOut(group, { shift = m.DOWN }), m.FadeOut(brace),
           m.FadeOut(label), { lag_ratio = 0.3 }))
         number:generate_target()
         number.target:scale(2):set_color(m.YELLOW)
         scene:play(m.MoveToTarget(number))
         scene:play(m.Transform(matrix, m.Tex('x^2', { font_size = 72 })))
         scene:play(curve:animate():rotate(math.pi / 2):set_stroke(m.RED, 8))
         scene:wait()
         scene:install()",
    );
    let duration = runtime.info().unwrap().config.duration;
    assert!(duration > 14.0, "{duration}");
    for i in 0..=200 {
        let t = duration * f64::from(i) / 200.0;
        let frame = runtime.frame(t).unwrap_or_else(|e| panic!("t = {t}: {e}"));
        assert!(
            frame
                .drawing
                .positions
                .iter()
                .flatten()
                .all(|c| c.is_finite()),
            "t = {t}"
        );
    }
}

#[test]
fn three_d_scenes_draw_surfaces_and_fixed_text() {
    let (mut runtime, _) = load(
        "local scene = m.ThreeDScene()
         scene:set_camera_orientation({ phi = 70 * m.DEGREES, theta = 30 * m.DEGREES })
         local axes = m.ThreeDAxes()
         local sphere = m.Sphere({ radius = 1.5, opacity = 0.5 })
         local title = m.Text('A sphere')
         scene:add_fixed_in_frame_mobjects(title:to_corner(m.UL))
         scene:play(m.Create(axes), m.Create(sphere))
         scene:play(m.Rotate(sphere, math.pi, { axis = m.OUT }))
         scene:begin_ambient_camera_rotation(0.3)
         scene:play(m.FadeOut(sphere))
         scene:install()",
    );
    let frame = runtime.frame(1.5).unwrap().clone();
    // The sphere is model geometry (translucent), the axes are drawings.
    assert!(!frame.mesh.positions.is_empty() && !frame.drawing.positions.is_empty());
    assert!(frame.mesh.colors.iter().all(|c| (c[3] - 0.5).abs() < 1e-6));
    // z up: the sphere reaches world y = 1.5.
    let top = frame
        .mesh
        .positions
        .iter()
        .map(|p| p[1])
        .fold(f32::MIN, f32::max);
    assert!((top - 1.5).abs() < 1e-3, "{top}");
    let config = &runtime.info().unwrap().config;
    assert!(config.camera.len() > 10);
}

#[test]
fn background_rectangles_cover_what_was_drawn_before() {
    let (_, logs) = load(
        "local scene = m.Scene()
         local plane = m.NumberPlane()
         scene:add(plane)
         local t = m.Text('label')
         local back = m.BackgroundRectangle(t)
         scene:add(m.VGroup(back, t))
         -- The backing given after its text still goes under it.
         local u = m.Text('other')
         scene:add(m.VGroup(u, m.BackgroundRectangle(u)))
         local leaves = scene.checkpoints[#scene.checkpoints].leaves
         local at = {}
         for i, leaf in ipairs(leaves) do at[leaf] = i end
         local last_plane = 0
         for _, leaf in ipairs(plane:family_leaves()) do last_plane = math.max(last_plane, at[leaf]) end
         print(at[back] > last_plane, at[back] + 1 == at[t], at[u] - 1 == at[leaves[at[u] - 1]],
           leaves[at[u] - 1].backing == u)",
    );
    assert_eq!(logs, ["true\ttrue\ttrue\ttrue"]);
}

#[test]
fn fade_out_removes_members_added_on_their_own() {
    let (mut runtime, _) = load(
        "local scene = m.Scene()
         local a, b = m.Square(), m.Circle()
         scene:play(m.LaggedStartMap(m.FadeIn, m.VGroup(a, b)))
         scene:add(a, b)
         scene:play(m.FadeOut(m.VGroup(a, b)))
         scene:wait(1)
         scene:install()",
    );
    assert!(!runtime.frame(0.5).unwrap().drawing.positions.is_empty());
    assert!(runtime.frame(2.5).unwrap().drawing.positions.is_empty());
}

#[test]
fn axes_keep_ranges_and_points_align() {
    let (_, logs) = load(
        "local axes = m.Axes({ x_range = { 0, 5, 1 }, y_range = { 0, 9, 1 } })
         print(axes.x_range[2], axes.y_range[2], m.ThreeDAxes({ z_range = { -2, 2, 1 } }).z_range[1])
         local s = m.Square({ side_length = 1 })
         s:align_to(axes:c2p(1, 0), m.RIGHT)
         s:align_to({ 0, 2, 0 }, m.UP)
         print(math.abs(s:get_right()[1] - axes:c2p(1, 0)[1]) < 1e-9, math.abs(s:get_top()[2] - 2) < 1e-9)",
    );
    assert_eq!(logs, ["5\t9\t-2", "true\ttrue"]);
}

#[test]
fn clipped_plots_stop_at_the_window() {
    let (_, logs) = load(
        "local axes = m.Axes({ x_range = { -3, 3, 1 }, y_range = { -2, 2, 1 } })
         local graph = axes:plot(function(x) return x ^ 3 end, { clip = true })
         local tan = axes:plot(math.tan, { clip = { -1, 1 } })
         local lo, hi = graph:get_bounds()
         print(#graph.submobjects, #tan.submobjects >= 2,
           math.abs(hi[2] - axes:c2p(0, 2)[2]) < 1e-9, math.abs(lo[2] - axes:c2p(0, -2)[2]) < 1e-9,
           graph.underlying_function(2) == 8)",
    );
    assert_eq!(logs, ["1\ttrue\ttrue\ttrue\ttrue"]);
}

#[test]
fn stopped_ambient_rotation_keeps_later_moves_absolute() {
    let (runtime, _) = load(
        "local scene = m.ThreeDScene()
         scene:set_camera_orientation({ phi = 60 * m.DEGREES, theta = -90 * m.DEGREES })
         scene:add(m.ThreeDAxes())
         scene:begin_ambient_camera_rotation(0.5)
         scene:wait(2)
         scene:stop_ambient_camera_rotation()
         scene:wait(1)
         scene:move_camera({ theta = 0, run_time = 1 })
         scene:install()",
    );
    let config = &runtime.info().unwrap().config;
    let at = |time: f64| pipeline_script::camera_path::pose_at(&config.camera, time).unwrap();
    // While stopped the camera stays turned by 1 radian; the move ends at theta = 0.
    let turned = at(2.5);
    assert!((turned.yaw - 1.0).abs() < 1e-3, "{turned:?}");
    let end = at(4.0);
    assert!(
        (end.yaw - std::f64::consts::FRAC_PI_2).abs() < 1e-6,
        "{end:?}"
    );
}

#[test]
fn surfaces_take_colours_by_value() {
    let (mut runtime, _) = load(
        "local scene = m.ThreeDScene()
         local axes = m.ThreeDAxes()
         local s = m.Surface(function(u, v) return { u, v, u } end,
           { u_range = { -2, 2 }, v_range = { -2, 2 }, resolution = { 8, 8 } })
         s:set_fill_by_value(axes, { m.BLUE, m.RED }, 3)
         scene:add(s)
         scene:wait(1)
         scene:install()",
    );
    let colors = &runtime.frame(0.5).unwrap().mesh.colors;
    assert_eq!(colors.len(), 81);
    // z = u runs from -2 (bluer) to 2 (redder) across the z axis' -4..4.
    let (first, last) = (colors[0], colors[8]);
    assert!(
        first[0] < last[0] && first[2] > last[2],
        "{first:?} {last:?}"
    );
}

#[test]
fn linear_transformation_scenes_move_plane_vectors_and_labels() {
    let (_, logs) = load(
        "local scene = m.LinearTransformationScene({ show_coordinates = true })
         local v = scene:add_vector({ 1, 2 })
         local label = m.Text('v'):move_to({ 1, 2.4, 0 })
         scene:add_moving_mobject(label)
         local blob = m.Circle({ radius = 0.5 }):move_to({ 2, 0, 0 })
         scene:add_transformable_mobject(blob)
         scene:apply_matrix({ { 0, -1 }, { 1, 0 } })
         local function p(q) return string.format('%.3f %.3f', q[1], q[2]) end
         print(p(scene.i_hat:get_end()), p(scene.j_hat:get_end()), p(v:get_end()),
           p(label:get_center()), p(blob:get_center()), scene:duration())
         print(#scene.background_plane.coordinate_labels.submobjects, p(scene.plane:c2p(1, 0)),
           p(scene.plane:get_vector({ 1, 1 }):get_end()))",
    );
    assert_eq!(
        logs,
        [
            "0.000 1.000\t-1.000 0.000\t-2.000 1.000\t-2.400 1.000\t0.000 2.000\t4",
            "2\t0.000 1.000\t-1.000 1.000",
        ]
    );
}

#[test]
fn two_d_scenes_keep_their_frame_unless_the_script_frames_it() {
    let view = |body: &str| {
        let (runtime, _) = load(body);
        runtime.info().unwrap().config.view.frame_aspect
    };
    let wide = view("local scene = m.Scene() scene:add(m.Square()) scene:install()");
    assert!((wide.unwrap() - 16.0 / 9.0).abs() < 1e-9, "{wide:?}");
    let zoomed =
        "local scene = m.Scene() scene:set_camera_orientation({ zoom = 0.8 }) scene:install()";
    assert_eq!(view(zoomed), None);
    let own =
        "function pipeline.conf(t) t.camera = { { time = 0, yaw = 0, pitch = 0, radius = 12 } } end
         local scene = m.Scene() scene:install()";
    assert_eq!(view(own), None);
    let forced = "local scene = m.Scene({ fit = 'contain', frame_width = 6, frame_height = 8 })
         scene:set_camera_orientation({ zoom = 0.8 }) scene:install()";
    assert!((view(forced).unwrap() - 0.75).abs() < 1e-9);
    assert_eq!(view("local scene = m.ThreeDScene() scene:install()"), None);
}

#[test]
fn fixed_in_frame_mobjects_use_frame_coordinates_in_front() {
    // A square in the frame's upper right corner lands at the same place on
    // screen whatever the zoom, and the later of two overlapping fixed
    // squares sits nearer the camera.
    let corner = |zoom: f64| {
        let (mut runtime, _) = load(&format!(
            "local scene = m.ThreeDScene()
             scene:set_camera_orientation({{ phi = 70 * m.DEGREES, theta = 30 * m.DEGREES, zoom = {zoom} }})
             scene:add(m.Sphere())
             local back = m.Square({{ side_length = 1 }}):set_fill(m.BLACK, 1):to_corner(m.UR, 0)
             local front = m.Square({{ side_length = 0.5 }}):set_fill(m.RED, 1):move_to(back)
             scene:add_fixed_in_frame_mobjects(back, front)
             scene:wait(1)
             scene:install()"
        ));
        let key = runtime.info().unwrap().config.camera[0];
        let frame = runtime.frame(0.5).unwrap().clone();
        let pose = pipeline_script::camera_path::pose_at(&[key], 0.0).unwrap();
        let (sy, cy) = pose.yaw.sin_cos();
        let (sp, cp) = (-pose.pitch).sin_cos();
        let right = [cy, 0.0, -sy];
        let up = [sy * sp, cp, cy * sp];
        let back = [sy * cp, -sp, cy * cp];
        let eye: Vec<f64> = (0..3)
            .map(|i| pose.focus[i] + back[i] * pose.radius)
            .collect();
        let half = (std::f64::consts::PI / 8.0).tan();
        let screen = |p: [f32; 3]| {
            let d: Vec<f64> = (0..3).map(|i| f64::from(p[i]) - eye[i]).collect();
            let dot = |a: [f64; 3]| a[0] * d[0] + a[1] * d[1] + a[2] * d[2];
            let depth = -dot(back);
            (dot(right) / depth / half, dot(up) / depth / half, depth)
        };
        let points: Vec<_> = frame.drawing.positions.iter().map(|&p| screen(p)).collect();
        let top = points.iter().map(|p| p.1).fold(f64::MIN, f64::max);
        let (first, last) = (points[0].2, points[points.len() - 1].2);
        (top, first > last)
    };
    // The top edge's stroke reaches half its width past the frame.
    let (top, ordered) = corner(1.0);
    assert!((top - 1.0).abs() < 1e-2, "{top}");
    assert!(ordered);
    let (zoomed_top, _) = corner(1.5);
    assert!((zoomed_top - top).abs() < 1e-4, "{zoomed_top}");
}

#[test]
fn contours_follow_level_curves() {
    let (_, logs) = load(
        "local axes = m.Axes({ x_range = { -2, 2, 1 }, y_range = { -2, 2, 1 }, x_length = 4, y_length = 4 })
         local rings = axes:get_contours(function(x, y) return x * x + y * y end, { 1, 2.25 },
           { colors = { m.RED, m.BLUE } })
         local worst = 0
         for _, ring in ipairs(rings.submobjects) do
           for _, p in ipairs(ring:get_all_points()) do
             local x, y = axes:p2c(p)
             worst = math.max(worst, math.abs(math.sqrt(x * x + y * y) - math.sqrt(ring.level)))
           end
         end
         print(#rings.submobjects, worst < 0.02, rings[1]:get_color() == m.RED and 'red' or rings[1]:get_color())",
    );
    assert_eq!(logs, ["2\ttrue\tred"]);
}

#[test]
fn groups_index_and_redrawn_mobjects_have_bounds() {
    let (_, logs) = load(
        "local a, b = m.Square(), m.Circle()
         local g = m.VGroup(a, b)
         local x = m.ValueTracker(3)
         local dot = m.always_redraw(function() return m.Dot({ x:get_value(), 0, 0 }) end)
         local label = m.Square({ side_length = 0.5 }):next_to(dot, m.UP, 0)
         print(g[1] == a, g[2] == b, g[3] == nil, string.format('%.2f', label:get_center()[1]))",
    );
    assert_eq!(logs, ["true\ttrue\ttrue\t3.00"]);
}

#[test]
fn edges_follow_the_scene_frame() {
    let (_, logs) = load(
        "local function top(mob) return string.format('%.2f', mob:get_critical_point(m.UP)[2]) end
         local before = m.Square({ side_length = 1 }):to_edge(m.UP, 0.5)
         m.Scene({ fit = 'contain', frame_width = 8.4, frame_height = 10.5 })
         local after = m.Square({ side_length = 1 }):to_edge(m.UP, 0.5)
         local corner = m.Square({ side_length = 1 }):to_corner(m.UR, 0)
         print(top(before), top(after), string.format('%.2f', corner:get_critical_point(m.RIGHT)[1]))",
    );
    // The default 14.22 x 8 frame, then the scene's 8.4 x 10.5 one.
    assert_eq!(logs, ["3.50\t4.75\t4.20"]);
}

#[test]
fn surfaces_morph_under_transform() {
    let (_, logs) = load(
        "local scene = m.ThreeDScene()
         local flat = m.Surface(function(u, v) return { u, v, 0 } end, { resolution = { 4, 4 } })
         local raised = m.Surface(function(u, v) return { u, v, 2 } end, { resolution = { 8, 6 } })
         scene:add(flat)
         scene:play(m.Transform(flat, raised), { rate_func = m.linear })
         local z = scene:evaluate(0.5, function() return flat:get_center()[3] end)
         print(string.format('%.2f %.2f', z, flat:get_center()[3]))",
    );
    assert_eq!(logs, ["1.00 2.00"]);
}

#[test]
fn stroke_widths_stay_the_same_on_screen_as_the_camera_zooms() {
    let width = |zoom: f64| {
        let (mut runtime, _) = load(&format!(
            "local scene = m.Scene()
             scene:set_camera_orientation({{ zoom = {zoom} }})
             scene:add(m.Line({{ -1, 0, 0 }}, {{ 1, 0, 0 }}, {{ stroke_width = 4 }}))
             scene:wait(1)
             scene:install()"
        ));
        let (lo, hi) = bounds(runtime.frame(0.5).unwrap());
        f64::from(hi[1] - lo[1])
    };
    assert!((width(1.0) - 0.04).abs() < 1e-4);
    assert!((width(2.0) - 0.02).abs() < 1e-4);
}

#[test]
fn transforms_follow_path_arcs() {
    let (_, logs) = load(
        "local scene = m.Scene()
         local d = m.Dot({ 1, 0, 0 })
         scene:add(d)
         scene:play(m.Transform(d, m.Dot({ -1, 0, 0 }), { path_arc = math.pi, rate_func = m.linear }))
         local p = scene:evaluate(0.5, function() return d:get_center() end)
         print(string.format('%.3f %.3f', p[1], p[2]))",
    );
    assert_eq!(logs, ["0.000 1.000"]);
}

#[test]
fn zoomed_scenes_show_the_frame_magnified_in_the_display() {
    // A line through the origin under the zoomed frame shows in the display
    // (3 x 3 in the upper right corner) 3 / 0.45 times thicker, cut at the
    // display's sides.
    let (mut runtime, logs) = load(
        "local scene = m.ZoomedScene()
         scene:add(m.Line({ -1, 0, 0 }, { 1, 0, 0 }, { stroke_width = 4 }))
         scene:activate_zooming()
         scene:play(scene.zoomed_camera.frame:animate():shift({ 0, 0.1, 0 }))
         local c = scene.zoomed_display:get_center()
         print(string.format('%.4f %.4f %.4f', scene:get_zoom_factor(), c[1], c[2]))
         scene:install()",
    );
    let v = numbers(&logs[0]);
    assert!((v[0] - 0.15).abs() < 1e-9);
    let (cx, cy) = (v[1], v[2]);
    assert!((cx - (64.0 / 9.0 - 2.0)).abs() < 1e-3 && (cy - 2.0).abs() < 1e-9);
    let mut inset = |t: f64| -> Vec<[f32; 3]> {
        let frame = runtime.frame(t).unwrap();
        let used: std::collections::BTreeSet<u32> = frame.drawing.indices.iter().copied().collect();
        used.iter()
            .map(|&i| frame.drawing.positions[i as usize])
            .filter(|p| f64::from(p[0]) > cx - 1.6)
            .collect()
    };
    let half = 0.04 * 3.0 / 0.45 / 2.0;
    let start = inset(0.0);
    let (lo, hi) = start.iter().fold((f64::MAX, f64::MIN), |(lo, hi), p| {
        (lo.min(f64::from(p[0])), hi.max(f64::from(p[0])))
    });
    // The backing and border span the display; the line inside it too.
    assert!((lo - (cx - 1.5 - 0.015)).abs() < 1e-3, "{lo}");
    assert!((hi - (cx + 1.5 + 0.015)).abs() < 1e-3, "{hi}");
    let ribbon: Vec<_> = start
        .iter()
        .filter(|p| (f64::from(p[1]) - cy).abs() < 0.5)
        .map(|p| f64::from(p[1]) - cy)
        .collect();
    assert!(
        ribbon.iter().any(|y| (y.abs() - half).abs() < 1e-4),
        "{ribbon:?}"
    );
    // Raising the frame by 0.1 lowers the line in the display by 0.1 x 3 / 0.45.
    let end = inset(1.0);
    let shifted = end
        .iter()
        .any(|p| (f64::from(p[1]) - (cy - 0.1 * 3.0 / 0.45 + half)).abs() < 1e-3);
    assert!(shifted);
}

#[test]
fn zoomed_displays_pop_out_of_the_frame() {
    let (_, logs) = load(
        "local scene = m.ZoomedScene({ zoom_factor = 0.5, zoomed_display_center = { 3, 0, 0 },
           zoomed_display_width = 2, zoomed_display_height = 2 })
         scene.zoomed_camera.frame:move_to({ -3, 0, 0 })
         scene:activate_zooming({ animate = true })
         for _, t in ipairs({ 0, 1, 2, 2.5, 3 }) do
           scene:evaluate(t, function()
             local frame, display = scene.zoomed_camera.frame, scene.zoomed_display
             print(string.format('%.3f %.3f %.3f', frame:get_width(), display:get_center()[1],
               display.display:get_width()))
           end)
         end
         print(scene:duration())",
    );
    let rows: Vec<Vec<f64>> = logs[..5].iter().map(|l| numbers(l)).collect();
    // The frame shrinks from the whole frame width over 2 seconds.
    assert!((rows[0][0] - 128.0 / 9.0).abs() < 1e-3, "{rows:?}");
    assert!(rows[1][0] < rows[0][0] && rows[1][0] > 1.0);
    assert!((rows[2][0] - 1.0).abs() < 1e-9);
    // Then the display grows out of it, from x = -3 to 3.
    assert!((rows[2][1] + 3.0).abs() < 1e-9 && (rows[2][2] - 1.0).abs() < 1e-9);
    assert!(rows[3][1] > -3.0 && rows[3][1] < 3.0);
    assert!((rows[4][1] - 3.0).abs() < 1e-9 && (rows[4][2] - 2.0).abs() < 1e-9);
    assert_eq!(logs[5], "3");
}

#[test]
fn added_zoomed_cameras_show_their_own_frames() {
    // The scene's camera looks at a line through the origin; an added one
    // (zoom factor 0.3, display below the first) at empty space, until its
    // frame moves onto the line.
    let (mut runtime, logs) = load(
        "local scene = m.ZoomedScene({ zoomed_display_center = { 3, 2, 0 } })
         scene:add(m.Line({ -1, 0, 0 }, { 1, 0, 0 }, { stroke_width = 4 }))
         local cam, display = scene:add_zoomed_camera({ zoom_factor = 0.3,
           zoomed_display_center = { 3, -2, 0 }, zoomed_camera_frame_starting_position = { 0, 2, 0 } })
         scene:activate_zooming()
         scene:activate_zooming({ camera = cam })
         scene:play(cam.frame:animate():move_to({ 0, 0, 0 }))
         local d = display:get_center()
         print(string.format('%.4f %.4f %.4f %.4f %.4f', scene:get_zoom_factor(),
           scene:get_zoom_factor(cam), d[1], d[2], cam.frame:get_width()))
         scene:install()",
    );
    assert_eq!(logs[0], "0.1500 0.3000 3.0000 -2.0000 0.9000");
    let mut ribbon = |t: f64, cy: f64| -> Vec<f64> {
        let frame = runtime.frame(t).unwrap();
        let used: std::collections::BTreeSet<u32> = frame.drawing.indices.iter().copied().collect();
        used.iter()
            .map(|&i| frame.drawing.positions[i as usize])
            .filter(|p| f64::from(p[0]) > 1.4 && (f64::from(p[1]) - cy).abs() < 1.0)
            .map(|p| (f64::from(p[1]) - cy).abs())
            .collect()
    };
    // Stroke width 4 is 0.04 wide, magnified 1 / 0.15 and 1 / 0.3 times.
    let has = |ys: &[f64], half: f64| ys.iter().any(|y| (y - half).abs() < 1e-4);
    assert!(has(&ribbon(0.0, 2.0), 0.04 / 0.15 / 2.0));
    assert!(ribbon(0.0, -2.0).is_empty());
    let below = ribbon(1.0, -2.0);
    assert!(has(&below, 0.04 / 0.3 / 2.0), "{below:?}");
}

#[test]
fn added_zoomed_displays_pop_out_of_their_frames() {
    let (_, logs) = load(
        "local scene = m.ZoomedScene()
         local cam, display = scene:add_zoomed_camera({ zoomed_display_center = { 3, 0, 0 },
           zoomed_camera_frame_starting_position = { -3, 0, 0 } })
         scene:play(scene:get_zoomed_display_pop_out_animation({ camera = cam, run_time = 2 }))
         for _, t in ipairs({ 0, 2 }) do
           scene:evaluate(t, function() print(string.format('%.3f', display:get_center()[1])) end)
         end
         print(string.format('%g %s', scene:duration(), tostring(scene.zoomed_display:get_center()[1] > 0)))",
    );
    assert_eq!(logs, ["-3.000", "3.000", "2 true"]);
}

#[test]
fn arrow_tips_in_3d_zoom_with_the_scene_as_in_manim() {
    // An Arrow3D along x: its cone is the widest part, half its tip length
    // across. Tips and Arrow3D shafts are geometry in manim, so they keep
    // their world size and grow on screen as the camera zooms in.
    let radius = |zoom: f64, stroke: f64| {
        let (mut runtime, _) = load(&format!(
            "local scene = m.ThreeDScene()
             scene:set_camera_orientation({{ phi = 70 * m.DEGREES, theta = 30 * m.DEGREES, zoom = {zoom} }})
             scene:add(m.Arrow3D({{ 0, 0, 0 }}, {{ 2, 0, 0 }}, {{ stroke_width = {stroke}, tip_length = 0.06 }}))
             scene:wait(1)
             scene:install()"
        ));
        let (lo, hi) = bounds(runtime.frame(0.5).unwrap());
        f64::from(hi[1] - lo[1]) / 2.0
    };
    let (one, five) = (radius(1.0, 1.6), radius(5.0, 1.6));
    assert!((one - 0.03).abs() < 1e-3, "{one}");
    assert!((five - 0.03).abs() < 1e-3, "{five}");
    // A shaft wider than the tip shows its world width: stroke 10 is 0.1.
    let shaft = radius(5.0, 10.0);
    assert!((shaft - 0.05).abs() < 2e-3, "{shaft}");
}

#[test]
fn animations_in_one_play_keep_their_own_run_times() {
    // As in manim: a 1 s FadeIn played with a 4 s animation is done after
    // 1 s; a run time given to `play` is every animation's.
    let (mut runtime, _) = load(
        "local scene = m.Scene()
         local t = m.ValueTracker(0)
         local a, b = m.Square({ fill_opacity = 1, stroke_width = 0 }), m.Circle({ fill_opacity = 1, stroke_width = 0 })
         scene:play(m.ChangeValue(t, 1, { run_time = 4 }), m.FadeIn(a, { run_time = 1 }))
         scene:play(m.FadeIn(b, { run_time = 1 }), { run_time = 2 })
         scene:install()",
    );
    let alpha = |runtime: &mut Runtime, time: f64| {
        let frame = runtime.frame(time).unwrap();
        frame
            .drawing
            .colors
            .iter()
            .map(|c| c[3])
            .fold(0.0f32, f32::max)
    };
    assert_eq!(runtime.info().unwrap().config.duration, 6.0);
    assert!((alpha(&mut runtime, 1.5) - 1.0).abs() < 1e-3);
    assert!((alpha(&mut runtime, 3.0) - 1.0).abs() < 1e-3);
    // The second play's FadeIn spans its 2 s: halfway (smooth) at 5 s.
    let (mut second, _) = load(
        "local scene = m.Scene()
         scene:play(m.FadeIn(m.Circle({ fill_opacity = 1, stroke_width = 0 }), { run_time = 1 }), { run_time = 2 })
         scene:install()",
    );
    assert!((alpha(&mut second, 1.0) - 0.5).abs() < 1e-2);
}

#[test]
fn backings_hide_what_is_under_them_as_in_manim() {
    // Manim blends in sRGB: a black backing at 0.85 leaves 15% of what is
    // under it. The view blends linear light, so the drawn opacity is
    // 1 - 0.15^2.2.
    let (mut runtime, _) = load(
        "local scene = m.Scene()
         local t = m.Text('x')
         scene:add(m.VGroup(m.BackgroundRectangle(t, { fill_opacity = 0.85 }), t))
         scene:wait(1)
         scene:install()",
    );
    let frame = runtime.frame(0.5).unwrap();
    let backing = frame
        .drawing
        .colors
        .iter()
        .find(|c| c[0] == 0.0 && c[3] < 1.0)
        .unwrap();
    let want = 1.0 - 0.15f32.powf(2.2);
    assert!((backing[3] - want).abs() < 1e-3, "{backing:?}");
}

#[test]
fn axis_tips_seen_end_on_fade_out_but_vectors_stay() {
    // The z axis ends at 4 with its tip reaching 4.1 (world y); looking
    // straight down, the tip goes, an upright user vector stays.
    let top = |phi: f64, vector: bool| {
        let (mut runtime, _) = load(&format!(
            "local scene = m.ThreeDScene()
             scene:set_camera_orientation({{ phi = {phi} * m.DEGREES, theta = -90 * m.DEGREES }})
             scene:add(m.ThreeDAxes())
             if {vector} then scene:add(m.Arrow3D({{ 1, 1, 0 }}, {{ 1, 1, 4.1 }})) end
             scene:wait(1)
             scene:install()"
        ));
        let (_, hi) = bounds(runtime.frame(0.5).unwrap());
        hi[1]
    };
    assert!((top(70.0, false) - 4.1).abs() < 1e-3);
    assert!(top(0.0, false) < 4.05, "{}", top(0.0, false));
    assert!((top(0.0, true) - 4.1).abs() < 1e-3);
}

#[test]
fn groups_count_their_submobjects_with_len() {
    // Lua 5.1 takes `#` of a table as its array length and never asks
    // `__len` (lvm.c OP_LEN), so `#group` stays 0; `group:len()` counts.
    // `newproxy` userdata do get `__len`, but mobjects are tables.
    let (_, logs) = load(
        "local g = m.VGroup(m.Square(), m.Circle(), m.Dot())
         local axes = m.Axes()
         local p = newproxy(true)
         getmetatable(p).__len = function() return 7 end
         print(g:len(), #g.submobjects, #g, axes:len(), #p)",
    );
    assert_eq!(logs, ["3\t3\t0\t2\t7"]);
}

#[test]
fn matrices_lay_out_entries_between_brackets_like_manim() {
    let (_, logs) = load(
        "local A = m.Matrix({ { 1, 2 }, { 3, 4 } }):set_column_colors(m.GREEN, m.RED)
         local cols, rows = A:get_columns(), A:get_rows()
         local e = A:get_mob_matrix()
         print(A:get_entries():len(), cols:len(), cols[1]:len(), rows:len(), A[1] == A:get_entries(),
           A[2] == A:get_brackets())
         print(e[2][1]:get_color() == m.GREEN, e[1][2]:get_color() == m.RED)
         local l, r = A:get_brackets()[1], A:get_brackets()[2]
         print(l:get_right()[1] <= e[1][1]:get_left()[1], r:get_left()[1] >= e[1][2]:get_right()[1],
           l:get_top()[2] > e[1][1]:get_top()[2], l:get_bottom()[2] < e[2][1]:get_bottom()[2])
         -- Entries align on their lower right corners at manim's pitches.
         print(string.format('%.3f %.3f', e[1][2]:get_right()[1] - e[1][1]:get_right()[1],
           e[1][1]:get_bottom()[2] - e[2][1]:get_bottom()[2]))
         local c = A:get_center()
         print(string.format('%.3f %.3f', c[1], c[2]))
         -- A flat list is one column; wide entries widen the pitch.
         local v = m.Matrix({ 'x', 'y', 'z' })
         print(#v:get_mob_matrix(), #v:get_mob_matrix()[1])
         local w = m.Matrix({ { '\\\\cos\\\\theta + \\\\sin\\\\theta', 0 } }):get_mob_matrix()[1]
         print(w[1]:get_right()[1] < w[2]:get_left()[1])
         local I = m.IntegerMatrix({ { 2, -1 } })
         local D = m.DecimalMatrix({ { 0.25 } })
         local dot = m.Dot()
         local O = m.MobjectMatrix({ { dot } })
         print(I:get_mob_matrix()[1][2].value, I:get_mob_matrix()[1][2].text,
           D:get_mob_matrix()[1][1].text, O:get_mob_matrix()[1][1] == dot)
         local copy = A:copy()
         print(copy:get_mob_matrix()[1][1] ~= e[1][1], copy:get_entries()[1] == copy:get_mob_matrix()[1][1])
         local small = m.Matrix({ { 1, 2 }, { 3, 4 } }, { font_size = 24 })
         print(string.format('%.3f', small:get_width() / m.Matrix({ { 1, 2 }, { 3, 4 } }):get_width()))",
    );
    assert_eq!(logs[0], "4\t2\t2\t2\ttrue\ttrue");
    assert_eq!(logs[1], "true\ttrue");
    assert_eq!(logs[2], "true\ttrue\ttrue\ttrue");
    assert_eq!(logs[3], "1.300 0.800");
    assert_eq!(logs[4], "0.000 0.000");
    assert_eq!(logs[5], "3\t1");
    assert_eq!(logs[6], "true");
    assert_eq!(logs[7], "-1\t$\\displaystyle -1$\t$\\displaystyle 0.2$\ttrue");
    assert_eq!(logs[8], "true\ttrue");
    assert_eq!(logs[9], "0.500");
}

#[test]
fn background_rectangles_go_behind_their_mobject() {
    let (_, logs) = load(
        "local t = m.Tex('x'):add_background_rectangle({ buff = 0.1 })
         local back = t.background_rectangle
         print(t[1] == back, back.backing == t, back.fill_opacity,
           string.format('%.2f', back:get_width() - t:get_width()) == '0.00')",
    );
    assert_eq!(logs, ["true\ttrue\t0.75\ttrue"]);
}

#[test]
fn fixed_in_frame_mobjects_follow_a_2d_camera() {
    // Focus (2, 1) at zoom 2 shows half the frame height: frame point
    // (1, 0) lands at (2.5, 1), and a 0.2 radius dot draws 0.1 wide.
    let (mut runtime, _) = load(
        "local scene = m.Scene()
         scene:set_camera_orientation({ focus = { 2, 1, 0 }, zoom = 2 })
         scene:add(m.Dot({ 1, 0, 0 }, { radius = 0.2 }):fix_in_frame())
         scene:wait(1)
         scene:install()",
    );
    let (lo, hi) = bounds(runtime.frame(0.5).unwrap());
    let center = [(lo[0] + hi[0]) / 2.0, (lo[1] + hi[1]) / 2.0];
    assert!(
        (center[0] - 2.5).abs() < 1e-3 && (center[1] - 1.0).abs() < 1e-3,
        "{lo:?} {hi:?}"
    );
    assert!((hi[0] - lo[0] - 0.2).abs() < 0.02, "{lo:?} {hi:?}");
}
