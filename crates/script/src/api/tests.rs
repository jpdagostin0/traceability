use std::f64::consts::PI;

use crate::{Runtime, ScriptError};

const TORUS: &str = r#"
function pipeline.conf(t)
  t.title = 'Breathing torus'
  t.timeline.duration = 8
end

function pipeline.load()
  volume = pipeline.timeline.track('volume', {
    { 0, 1.5 }, { 4, 4.0, 'smooth' }, { 8, 1.5, 'smooth' },
  }, { unit = 'u³' })
end

function pipeline.draw(pl)
  local R = 1.2
  local r = math.sqrt(volume:get() / (2 * math.pi ^ 2 * R))
  pl:setColor(0xa6e22e)
  pl:torus(0, 0, 0, R, r)
  pl:label(0.25, 0.5, '$V = 2\\pi^2 R r^2$')
end
"#;

fn loaded(source: &str) -> Runtime {
    let mut runtime = Runtime::new();
    if let Err(e) = runtime.load(source) {
        panic!("load failed: {e}");
    }
    runtime
}

/// A runtime whose `pipeline.draw` body is `body`; its first line is line 2.
fn eval(body: &str) -> Runtime {
    loaded(&format!("function pipeline.draw(pl)\n{body}\nend"))
}

fn load_error(source: &str) -> ScriptError {
    Runtime::new().load(source).expect_err("load should fail")
}

fn draw_error(body: &str) -> ScriptError {
    eval(body).frame(0.0).expect_err("frame should fail")
}

fn close(a: f64, b: f64, tolerance: f64) -> bool {
    (a - b).abs() <= tolerance * b.abs().max(1e-12)
}

#[test]
fn loads_the_reference_script() {
    let mut runtime = loaded(TORUS);
    let info = runtime.info().unwrap();
    assert_eq!(info.config.title, "Breathing torus");
    assert_eq!(info.config.duration, 8.0);
    assert_eq!(info.config.fps, 30.0);
    assert!(info.config.looping);
    assert_eq!(info.tracks.len(), 1);
    assert_eq!(info.tracks[0].name, "volume");
    assert_eq!(info.tracks[0].unit, "u³");
    assert_eq!(info.tracks[0].keyframes().len(), 3);

    let frame = runtime.frame(4.0).unwrap();
    assert!(close(frame.volume, 4.0, 0.01), "{}", frame.volume);
    assert_eq!(frame.time, 4.0);
    assert_eq!(frame.mesh.vertex_count(), 65 * 33);
    assert_eq!(frame.labels.len(), 1);
    assert_eq!(frame.labels[0].text, "$V = 2\\pi^2 R r^2$");
    assert_eq!(frame.values.len(), 1);
    assert_eq!(frame.values[0].1, 4.0);
    let green = [
        0xa6 as f32 / 255.0,
        0xe2 as f32 / 255.0,
        0x2e as f32 / 255.0,
        1.0,
    ];
    assert!(frame.mesh.colors.iter().all(|c| *c == green));
}

#[test]
fn frames_depend_only_on_time() {
    let mut runtime = loaded(TORUS);
    let first = runtime.frame(2.5).unwrap().mesh.clone();
    runtime.frame(7.0).unwrap();
    runtime.frame(0.0).unwrap();
    assert_eq!(runtime.frame(2.5).unwrap().mesh, first);
}

#[test]
fn samples_the_whole_timeline() {
    let mut runtime = loaded(TORUS);
    let samples = runtime.sample(128).unwrap();
    assert_eq!(samples.times.len(), 128);
    assert_eq!(samples.times[0], 0.0);
    assert_eq!(samples.times[127], 8.0);
    assert!(close(samples.volumes[0], 1.5, 0.01));
    assert!(close(samples.volumes[127], 1.5, 0.01));
    let peak = samples.volumes.iter().copied().fold(0.0, f64::max);
    assert!(close(peak, 4.0, 0.01), "{peak}");
    assert!(samples.areas.iter().all(|a| *a > 0.0));
    assert_eq!(runtime.sample(1).unwrap().times, [0.0]);
    assert!(runtime.sample(0).unwrap().times.is_empty());
}

#[test]
fn config_defaults_apply_without_conf() {
    let runtime = eval("");
    let config = &runtime.info().unwrap().config;
    assert_eq!(config.title, "Untitled");
    assert_eq!(config.duration, 10.0);
    assert_eq!(config.fps, 30.0);
    assert!(config.looping);
    assert_eq!((config.segments.nu, config.segments.nv), (64, 32));
}

#[test]
fn segments_config_drives_builtin_shapes() {
    let mut runtime = loaded(
        "function pipeline.conf(t) t.surface.segments = { 8, 4 } end
         function pipeline.draw(pl) pl:sphere(0, 0, 0, 1) end",
    );
    assert_eq!(runtime.frame(0.0).unwrap().mesh.vertex_count(), 9 * 5);
}

#[test]
fn requests_need_a_loaded_script() {
    let mut runtime = Runtime::new();
    assert_eq!(runtime.frame(0.0).unwrap_err().line, None);
    assert!(runtime.sample(4).is_err());
    assert!(runtime.export_obj(0.0).is_err());
}

#[test]
fn draw_is_required() {
    let error = load_error("function pipeline.load() end");
    assert!(
        error.message.contains("pipeline.draw is not defined"),
        "{error:?}"
    );
}

#[test]
fn failed_loads_keep_the_previous_script() {
    let mut runtime = loaded(TORUS);
    assert!(
        runtime
            .load("function pipeline.draw(pl) pl:sphere(")
            .is_err()
    );
    assert_eq!(runtime.info().unwrap().config.title, "Breathing torus");
    assert!(runtime.frame(1.0).is_ok());
}

#[test]
fn syntax_errors_carry_the_line() {
    let error = load_error("local a = 1\n\nlocal b = = 2\n");
    assert_eq!(error.line, Some(3));
    assert!(error.message.starts_with("script:3:"), "{error:?}");
}

#[test]
fn runtime_errors_carry_the_line() {
    let error = load_error("function pipeline.draw() end\n\nlocal x = nil + 1");
    assert_eq!(error.line, Some(3));

    let error = draw_error("local a = 1\nerror('boom')");
    assert_eq!(error.line, Some(3));
    assert_eq!(error.message, "script:3: boom");
}

#[test]
fn errors_without_position_use_the_traceback() {
    let error = draw_error("\n\nerror('plain', 0)");
    assert_eq!(error.line, Some(4));
    assert_eq!(error.message, "script:4: plain");
}

#[test]
fn errors_from_rust_name_the_function_and_line() {
    let error = draw_error("\npl:torus(0, 0, 0, 1)");
    assert_eq!(error.line, Some(3), "{error:?}");
    assert_eq!(
        error.message,
        "script:3: bad argument #5 to 'pl:torus' (number expected, got nil)"
    );

    let error = draw_error("pipeline.math.lerp(1, 2)");
    assert!(error.message.contains("pipeline.math.lerp"), "{error:?}");
    assert_eq!(error.line, Some(2));

    let error = draw_error("pl:pop()");
    assert_eq!(error.message, "script:2: pl:pop: no matching pl:push");
}

#[test]
fn errors_inside_surface_functions_point_into_them() {
    let error = draw_error(
        "pl:surface(function(u, v)
           if v > 0.5 then error('deep') end
           return u, v, 0
         end)",
    );
    assert_eq!(error.line, Some(3), "{error:?}");
    let error = draw_error("pl:surface(function(u, v) return u, v end)");
    assert!(
        error
            .message
            .contains("must return three finite numbers, got 0, 0, nil"),
        "{error:?}"
    );
    let error = draw_error("pl:surface(function(u, v) pl:sphere(0, 0, 0, 1) return u, v, 0 end)");
    assert!(
        error.message.contains("more than 2097152 vertices"),
        "{error:?}"
    );
}

#[test]
fn errors_do_not_poison_the_state() {
    let mut runtime = eval(
        "if pipeline.timeline.getTime() > 5 then error('late') end
         pl:push()
         pl:sphere(0, 0, 0, 1)",
    );
    for _ in 0..3 {
        assert!(runtime.frame(6.0).is_err());
        let frame = runtime.frame(1.0).unwrap();
        assert!(close(frame.volume, 4.0 / 3.0 * PI, 0.01));
    }
}

#[test]
fn runaway_allocation_fails_cleanly() {
    let mut runtime = eval("local t = {} while true do t[#t + 1] = ('x'):rep(1000000) .. #t end");
    let error = runtime.frame(0.0).unwrap_err();
    assert!(error.message.contains("not enough memory"), "{error:?}");
    let mut runtime = eval("pl:sphere(0, 0, 0, 1)");
    assert!(runtime.frame(0.0).is_ok());
}

#[test]
fn the_state_is_sandboxed() {
    let mut runtime = eval(
        "for _, name in ipairs({ 'io', 'os', 'debug', 'package', 'dofile', 'loadfile', 'module' }) do
           if _G[name] ~= nil then error(name .. ' is available') end
         end
         assert(string and table and math and coroutine)
         assert(not pcall(require, 'missing'))
         local f = assert(loadstring('return 1 + 1'))
         assert(f() == 2)
         local g, message = loadstring(string.dump(f))
         assert(g == nil and message)
         local parts = { 'return ', '3' }
         local h = assert(load(function() return table.remove(parts, 1) end))
         assert(h() == 3)",
    );
    runtime.frame(0.0).unwrap();
}

#[test]
fn print_is_captured() {
    let mut runtime = loaded(
        "print('loading', 1, nil, true)
         function pipeline.draw(pl) print('t =', pipeline.timeline.getTime()) end",
    );
    assert_eq!(runtime.take_logs(), ["loading\t1\tnil\ttrue"]);
    runtime.frame(0.5).unwrap();
    runtime.frame(2.0).unwrap();
    assert_eq!(runtime.take_logs(), ["t =\t0.5", "t =\t2"]);
    assert!(runtime.take_logs().is_empty());
}

#[test]
fn timeline_functions() {
    let mut runtime = loaded(
        "function pipeline.conf(t) t.timeline.duration = 4 end
         function pipeline.load()
           assert(pipeline.timeline.getTime() == 0)
           speed = pipeline.timeline.track('speed', { { 0, 0 }, { 2, 10, 'step' } })
           pipeline.timeline.track('size', { { time = 0, value = 1 }, { time = 4, value = 3, easing = 'in' } })
         end
         function pipeline.draw(pl)
           print(pipeline.timeline.getTime(), pipeline.timeline.getDuration(), pipeline.timeline.getProgress())
           print(speed:get(), speed:get(3), speed:getName(), tostring(speed))
           print(pipeline.timeline.get('size'), pipeline.timeline.get('size', 4))
         end",
    );
    let frame = runtime.frame(1.0).unwrap();
    let values: Vec<_> = frame
        .values
        .iter()
        .map(|(t, v)| (t.name.as_str(), *v))
        .collect();
    assert_eq!(values, [("speed", 0.0), ("size", 1.125)]);
    assert_eq!(
        runtime.take_logs(),
        ["1\t4\t0.25", "0\t10\tspeed\tTrack(speed)", "1.125\t3"]
    );
    runtime.frame(9.0).unwrap();
    assert_eq!(runtime.take_logs()[0], "9\t4\t1");
}

#[test]
fn track_declarations_are_validated() {
    for (code, needle) in [
        ("pipeline.timeline.track('a', {})", "at least one keyframe"),
        (
            "pipeline.timeline.track('a', { { 0 } })",
            "keyframe 1 needs a numeric time and value",
        ),
        (
            "pipeline.timeline.track('a', { 5 })",
            "keyframe 1 must be a table",
        ),
        (
            "pipeline.timeline.track('a', { { 0, 1, 'bounce' } })",
            "unknown easing 'bounce'",
        ),
        (
            "pipeline.timeline.track('a', { { 0, 1 } }, { unit = 3 })",
            "opts.unit must be a string",
        ),
        (
            "pipeline.timeline.get('missing')",
            "no track named 'missing'",
        ),
    ] {
        let error = load_error(&format!(
            "function pipeline.draw() end\nfunction pipeline.load()\n{code}\nend"
        ));
        assert!(error.message.contains(needle), "{code}: {error:?}");
        assert_eq!(error.line, Some(3), "{code}: {error:?}");
    }
}

#[test]
fn redeclaring_a_track_replaces_it() {
    let runtime = loaded(
        "function pipeline.load()
           pipeline.timeline.track('a', { { 0, 1 } })
           pipeline.timeline.track('b', { { 0, 2 } })
           pipeline.timeline.track('a', { { 0, 3 } })
         end
         function pipeline.draw() end",
    );
    let tracks = &runtime.info().unwrap().tracks;
    assert_eq!(tracks.len(), 2);
    assert_eq!((tracks[0].name.as_str(), tracks[0].value(0.0)), ("a", 3.0));
}

#[test]
fn math_helpers() {
    let mut runtime = eval(
        "local m = pipeline.math
         print(m.lerp(2, 4, 0.25), m.clamp(5, 0, 1), m.clamp(-1, 0, 1), m.clamp(0.5, 0, 1))
         print(m.smoothstep(0, 1, 0.5), m.smoothstep(0, 1, -1), m.smoothstep(0, 1, 2), m.smoothstep(1, 1, 1))
         print(m.remap(5, 0, 10, 100, 200), m.remap(1, 2, 2, 7, 9))",
    );
    runtime.frame(0.0).unwrap();
    assert_eq!(
        runtime.take_logs(),
        ["2.5\t1\t0\t0.5", "0.5\t0\t1\t1", "150\t7"]
    );
}

#[test]
fn colours() {
    let mut runtime = eval(
        "pl:setColor(0xff8000) pl:sphere(0, 0, 0, 1)
         pl:setColor(0.1, 0.2, 0.3) pl:sphere(0, 0, 0, 1)
         pl:setColor(0x0000ff, 0.5) pl:sphere(0, 0, 0, 1)
         pl:setColor(1, 1, 1, 0.25) pl:sphere(0, 0, 0, 1)",
    );
    let frame = runtime.frame(0.0).unwrap();
    let n = frame.mesh.vertex_count() / 4;
    let colors: Vec<_> = (0..4).map(|i| frame.mesh.colors[i * n]).collect();
    assert_eq!(
        colors,
        [
            [1.0, 128.0 / 255.0, 0.0, 1.0],
            [0.1, 0.2, 0.3, 1.0],
            [0.0, 0.0, 1.0, 0.5],
            [1.0, 1.0, 1.0, 0.25]
        ]
    );
    assert!(
        draw_error("pl:setColor(0x1000000)")
            .message
            .contains("0xRRGGBB")
    );
    assert!(draw_error("pl:setColor(0.5)").message.contains("0xRRGGBB"));
    assert!(
        draw_error("pl:setColor(1, nil, 1)")
            .message
            .contains("green is missing")
    );
}

/// Centre of the bounding box.
fn centre(positions: &[[f32; 3]]) -> [f64; 3] {
    let mut lo = [f64::INFINITY; 3];
    let mut hi = [f64::NEG_INFINITY; 3];
    for p in positions {
        for i in 0..3 {
            lo[i] = lo[i].min(f64::from(p[i]));
            hi[i] = hi[i].max(f64::from(p[i]));
        }
    }
    [0, 1, 2].map(|i| (lo[i] + hi[i]) / 2.0)
}

#[test]
fn transforms_place_shapes() {
    let mut runtime = eval(
        "pl:push()
           pl:translate(3, 0, 0)
           pl:scale(2)
           pl:sphere(0, 0, 0, 1)
         pl:pop()
         pl:push()
           pl:rotate(math.pi / 2, 0, 0, 1)
           pl:translate(2, 0, 0)
           pl:sphere(0, 0, 0, 1)
         pl:pop()
         pl:translate(0, 0, 5)
         pl:origin()
         pl:scale(1, 2, 3)
         pl:sphere(0, 0, 0, 1)",
    );
    let frame = runtime.frame(0.0).unwrap();
    let n = frame.mesh.vertex_count() / 3;
    let [a, b, c] = [0, 1, 2].map(|i| centre(&frame.mesh.positions[i * n..(i + 1) * n]));
    assert!(close(a[0], 3.0, 1e-3) && a[1].abs() < 1e-3, "{a:?}");
    assert!(b[0].abs() < 1e-3 && close(b[1], 2.0, 1e-3), "{b:?}");
    assert!(c.iter().all(|x| x.abs() < 1e-3), "{c:?}");
    // Volumes scale by 8, 1 and 6: 15 unit spheres in total.
    assert!(
        close(frame.volume, 15.0 * 4.0 / 3.0 * PI, 0.01),
        "{}",
        frame.volume
    );
    assert!(
        draw_error("pl:rotate(1, 0, 0, 0)")
            .message
            .contains("axis must not be zero")
    );
    assert!(
        draw_error("for i = 1, 65 do pl:push() end")
            .message
            .contains("stack is full")
    );
}

#[test]
fn matrices_transform_shapes() {
    let mut runtime = eval(
        "local M = mat.eye(4)
         M:setsub({1, 2, 3}, 4, mat{3, 0, 0})
         pl:push()
           pl:transform(M * mat.diag{2, 2, 2, 1})
           pl:sphere(0, 0, 0, 1)
         pl:pop()
         local c, s = math.cos(math.pi / 2), math.sin(math.pi / 2)
         pl:transform{{c, -s, 0}, {s, c, 0}, {0, 0, 1}}
         pl:translate(2, 0, 0)
         pl:sphere(0, 0, 0, 1)",
    );
    let frame = runtime.frame(0.0).unwrap();
    let n = frame.mesh.vertex_count() / 2;
    let [a, b] = [0, 1].map(|i| centre(&frame.mesh.positions[i * n..(i + 1) * n]));
    assert!(close(a[0], 3.0, 1e-3) && a[1].abs() < 1e-3, "{a:?}");
    assert!(b[0].abs() < 1e-3 && close(b[1], 2.0, 1e-3), "{b:?}");
    assert!(
        close(frame.volume, 9.0 * 4.0 / 3.0 * PI, 0.01),
        "{}",
        frame.volume
    );
    assert!(
        draw_error("pl:transform(mat.eye(2))")
            .message
            .contains("pl:transform: expected a 4x4 or 3x3 matrix, got 2x2")
    );
}

#[test]
fn mat_feeds_strokes_and_prints() {
    let mut runtime = loaded(
        "function pipeline.load()
           print(mat{{1, 2}, {3, 4}})
         end
         function pipeline.draw(pl)
           local t = mat.linspace(0, 2 * math.pi, 16).T
           local uv = mat.hcat(0.5 + 0.2 * mat.cos(t), 0.5 + 0.2 * mat.sin(t))
           pl:stroke(uv:points())
           pl:sphere(0, 0, 0, 1)
         end",
    );
    assert_eq!(runtime.take_logs(), ["   1   2\n   3   4"]);
    let frame = runtime.frame(0.0).unwrap();
    assert_eq!(frame.strokes[0].points.len(), 32);
}

#[test]
fn mirrored_closed_surfaces_still_face_outwards() {
    let mut runtime = eval("pl:scale(-1, 1, 1) pl:torus(0, 0, 0, 1, 0.25)");
    let frame = runtime.frame(0.0).unwrap();
    assert!(
        close(frame.volume, 2.0 * PI * PI * 0.0625, 0.01),
        "{}",
        frame.volume
    );
}

#[test]
fn custom_surfaces() {
    let mut runtime = eval(
        "pl:surface(function(u, v)
           return 2 * math.sin(v) * math.cos(u), math.cos(v), math.sin(v) * math.sin(u)
         end, { u = { 0, 2 * math.pi }, v = { 0, math.pi }, segments = { 96, 48 } })",
    );
    let frame = runtime.frame(0.0).unwrap();
    assert_eq!(frame.mesh.vertex_count(), 97 * 49);
    assert!(
        close(frame.volume, 4.0 / 3.0 * PI * 2.0, 0.01),
        "{}",
        frame.volume
    );
    assert_eq!(frame.mesh.uvs.first(), Some(&[0.0, 0.0]));
    assert_eq!(frame.mesh.uvs.last(), Some(&[1.0, 1.0]));

    for (opts, needle) in [
        ("{ u = 3 }", "opts.u must be a table"),
        ("{ v = { 0 } }", "opts.v must be { min, max }"),
        (
            "{ segments = { 0, 3 } }",
            "opts.segments must be { nu, nv }",
        ),
        (
            "{ segments = { 2000, 3 } }",
            "opts.segments must be { nu, nv }",
        ),
    ] {
        let error = draw_error(&format!(
            "pl:surface(function(u, v) return u, v, 0 end, {opts})"
        ));
        assert!(error.message.contains(needle), "{opts}: {error:?}");
    }
}

#[test]
fn labels() {
    let mut runtime = eval("pl:label(0.1, 0.9, 'a') pl:label(0.5, 0.5, 42)");
    let frame = runtime.frame(0.0).unwrap();
    assert_eq!(frame.labels.len(), 2);
    assert_eq!(
        (
            frame.labels[0].u,
            frame.labels[0].v,
            frame.labels[0].text.as_str()
        ),
        (0.1, 0.9, "a")
    );
    assert_eq!(frame.labels[1].text, "42");
}

#[test]
fn update_runs_before_draw() {
    let mut runtime = loaded(
        "function pipeline.update(time) radius = 1 + time end
         function pipeline.draw(pl) pl:sphere(0, 0, 0, radius) end",
    );
    let frame = runtime.frame(1.0).unwrap();
    assert!(close(frame.volume, 4.0 / 3.0 * PI * 8.0, 0.01));
    let error = load_error("pipeline.update = 3\nfunction pipeline.draw() end");
    assert!(
        error.message.contains("pipeline.update must be a function"),
        "{error:?}"
    );
}

#[test]
fn exports_obj() {
    let mut runtime = loaded(TORUS);
    let file = runtime.export_obj(4.0).unwrap();
    assert_eq!(file.name, "breathing-torus.obj");
    assert!(
        file.data
            .starts_with("# Breathing torus\no breathing-torus\nv ")
    );
    let count = |prefix: &str| file.data.lines().filter(|l| l.starts_with(prefix)).count();
    assert_eq!(
        (count("v "), count("vt "), count("vn "), count("f ")),
        (2145, 2145, 2145, 4096)
    );
}

#[test]
fn rejects_non_finite_times() {
    let mut runtime = loaded(TORUS);
    assert!(runtime.frame(f64::NAN).is_err());
    assert!(runtime.frame(f64::INFINITY).is_err());
}

#[test]
fn solids_measure_their_analytic_volumes() {
    let r = 0.5;
    for (call, exact, tolerance) in [
        ("pl:cube(1, 2, 3, 2)", 8.0, 1e-9),
        ("pl:box(0, 0, 0, 1, 2, 3)", 6.0, 1e-9),
        ("pl:cylinder(0, 0, 0, 0.5, 2)", PI * r * r * 2.0, 1e-2),
        ("pl:cone(0, 0, 0, 0.5, 2)", PI * r * r * 2.0 / 3.0, 1e-2),
        (
            "pl:capsule(0, 0, 0, 0.5, 2)",
            PI * r * r * (2.0 + 4.0 / 3.0 * r),
            1e-2,
        ),
        ("pl:plane(0, 3, 0, 2, 2)", 0.0, 0.0),
        ("pl:rect(0, 0, 3, 2, 2)", 0.0, 0.0),
        ("pl:plane(0, 3, 0, 2, 2) pl:cube(0, 0, 0, 1)", 1.0, 1e-9),
    ] {
        let mut runtime = eval(call);
        let frame = runtime.frame(0.0).unwrap();
        assert!(
            (frame.volume - exact).abs() <= tolerance * exact.max(1e-12) + 1e-12,
            "{call}: {}",
            frame.volume
        );
        assert!(frame.area > 0.0, "{call}");
    }
}

#[test]
fn shapes_are_recorded_with_names_and_dimensions() {
    let mut runtime = eval(
        "pl:sphere(0, 0, 0, 1)\npl:translate(2, 0, 0)\npl:scale(2)\npl:cylinder(0, 0, 0, 0.5, 1, { name = 'post' })\npl:plane(0, -1, 0, 4, 4)",
    );
    let frame = runtime.frame(0.0).unwrap();
    let shapes = &frame.shapes;
    assert_eq!(shapes.len(), 3);
    assert_eq!(
        (shapes[0].kind, shapes[0].name.as_str()),
        ("sphere", "sphere")
    );
    assert_eq!(shapes[0].first_triangle, 0);
    assert_eq!(shapes[1].first_triangle, shapes[0].triangle_count);
    assert_eq!(
        (shapes[1].kind, shapes[1].name.as_str()),
        ("cylinder", "post")
    );
    assert_eq!(shapes[1].dimensions, [("r", 1.0), ("h", 2.0)]);
    assert!(
        (shapes[1].min[0] - 1.0).abs() < 1e-4 && (shapes[1].max[1] - 1.0).abs() < 1e-4,
        "{:?}",
        shapes[1]
    );
    assert_eq!(shapes[2].volume, 0.0);
    let total = shapes.iter().map(|s| s.triangle_count).sum::<u32>() as usize;
    assert_eq!(total, frame.mesh.triangle_count());
}

#[test]
fn annotate_runs_after_draw_with_a_fresh_transform() {
    let mut runtime = loaded(
        "function pipeline.draw(pl) pl:translate(5, 0, 0) pl:setColor(0xff0000) pl:sphere(0, 0, 0, 1) end
function pipeline.annotate(pl)
  pl:label(0.5, 0.5, 'x', { color = 0xa6e22e })
  pl:stroke({ 0.1, 0.2, 0.3, 0.4 }, { width = 3, color = '#66D9EF' })
  pl:stroke({ 0.5, 0.5 })
  pl:callout(1, 0, 0, 'tip', { offset = { 0, 1, 0 } })
  pl:callout(0, 0, 0, 'plain')
end",
    );
    let frame = runtime.frame(0.0).unwrap();
    assert_eq!(frame.labels[0].color.as_deref(), Some("#a6e22e"));
    assert_eq!(frame.strokes.len(), 2);
    assert_eq!(frame.strokes[0].points, [0.1, 0.2, 0.3, 0.4]);
    assert_eq!(
        (frame.strokes[0].color.as_str(), frame.strokes[0].width),
        ("#66d9ef", 3.0)
    );
    assert_eq!(
        (frame.strokes[1].color.as_str(), frame.strokes[1].width),
        ("#f92672", 8.0)
    );
    assert_eq!(frame.callouts.len(), 2);
    assert_eq!(frame.callouts[0].anchor, [1.0, 0.0, 0.0]);
    assert_eq!(frame.callouts[0].offset, Some([0.0, 1.0, 0.0]));
    assert_eq!(frame.callouts[1].offset, None);
    assert!(!frame.callouts[0].auto);
}

#[test]
fn annotation_arguments_are_checked() {
    for (body, needle) in [
        (
            "pl:stroke({ 0.1 })",
            "pl:stroke: points must hold u, v pairs",
        ),
        (
            "pl:stroke({ 0.1, 'a' })",
            "pl:stroke: points must be finite numbers",
        ),
        (
            "pl:stroke({ 0.1, 0.2 }, { color = 'red' })",
            "opts.color must be 0xRRGGBB",
        ),
        ("pl:label(0, 0, 'a', { color = 0x1000000 })", "opts.color"),
        (
            "pl:callout(0, 0, 0, 'a', { offset = 3 })",
            "opts.offset must be",
        ),
        ("pl:cube(0, 0, 0, -1)", "pl:cube: a must not be negative"),
        ("pl:box(0, 0, 0, 1, 1)", "bad argument #6 to 'pl:box'"),
        (
            "pl:sphere(0, 0, 0, 1, { name = 3 })",
            "opts.name must be a string",
        ),
        (
            "pl:autoAnnotate({ limit = 1.5 })",
            "pl:autoAnnotate: opts.limit must be",
        ),
        ("pl:autoAnnotate(3)", "expected a table or boolean"),
    ] {
        let message = draw_error(body).message;
        assert!(message.contains(needle), "{body}: {message}");
    }
}

#[test]
fn auto_annotation_labels_shapes_with_units_from_tracks() {
    let source = "
function pipeline.conf(t) t.annotations.auto = true end
function pipeline.load() pipeline.timeline.track('volume', { { 0, 1 } }, { unit = 'cm³' }) end
function pipeline.draw(pl)
  pl:torus(0, 0, 0, 1.2, 0.4)
  pl:cube(3, 0, 0, 1, { name = 'block' })
end";
    let mut runtime = loaded(source);
    let frame = runtime.frame(0.0).unwrap();
    let texts: Vec<_> = frame.callouts.iter().map(|c| c.text.as_str()).collect();
    assert_eq!(texts.len(), 3, "{texts:?}");
    assert_eq!(texts[0], "torus: $R = 1.2$, $r = 0.4$ cm");
    assert_eq!(texts[1], "block (cube): $a = 1$ cm");
    assert!(
        texts[2].starts_with("$V = ") && texts[2].ends_with("cm³"),
        "{texts:?}"
    );
    assert!(frame.callouts.iter().all(|c| c.auto && c.offset.is_some()));
    // Anchors sit on the surface: on top of the cube, on the tube of the torus.
    assert!((frame.callouts[1].anchor[1] - 0.5).abs() < 1e-5);
    let [x, y, z] = frame.callouts[0].anchor.map(f64::from);
    let tube = ((x.hypot(z) - 1.2).powi(2) + y * y).sqrt();
    assert!(
        (tube - 0.4).abs() < 1e-3 && y > 0.35,
        "{:?}",
        frame.callouts[0].anchor
    );

    let off = loaded(&source.replace(
        "pl:cube(3, 0, 0, 1, { name = 'block' })",
        "pl:autoAnnotate(false)",
    ))
    .frame(0.0)
    .unwrap()
    .callouts
    .len();
    assert_eq!(off, 0);
    let mut runtime = eval(
        "pl:sphere(0, 0, 0, 1) pl:sphere(3, 0, 0, 0.5) pl:autoAnnotate({ limit = 1, volume = false, bounds = true, unit = 'm' })",
    );
    let frame = runtime.frame(0.0).unwrap();
    assert_eq!(frame.callouts.len(), 1);
    assert!(
        frame.callouts[0]
            .text
            .starts_with("sphere: $r = 1$ m; $2 \\times 2 \\times 2$ m"),
        "{}",
        frame.callouts[0].text
    );
}

#[test]
fn annotation_config_is_validated() {
    let error = load_error(
        "function pipeline.conf(t) t.annotations.limit = -1 end function pipeline.draw(pl) end",
    );
    assert!(
        error
            .message
            .contains("t.annotations.limit must be an integer"),
        "{}",
        error.message
    );
    let error = load_error(
        "function pipeline.conf(t) t.annotations.auto = 1 end function pipeline.draw(pl) end",
    );
    assert!(
        error
            .message
            .contains("t.annotations.auto must be a boolean"),
        "{}",
        error.message
    );
}
