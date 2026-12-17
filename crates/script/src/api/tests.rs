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

function pipeline.draw(pass)
  local R = 1.2
  local r = math.sqrt(volume:get() / (2 * math.pi ^ 2 * R))
  pass:setColor(0xa6e22e)
  pass:torus(0, 0, 0, R, r)
  pass:label(0.25, 0.5, '$V = 2\\pi^2 R r^2$')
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
    loaded(&format!("function pipeline.draw(pass)\n{body}\nend"))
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
         function pipeline.draw(pass) pass:sphere(0, 0, 0, 1) end",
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
            .load("function pipeline.draw(pass) pass:sphere(")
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
    let error = draw_error("\npass:torus(0, 0, 0, 1)");
    assert_eq!(error.line, Some(3), "{error:?}");
    assert!(error.message.contains("pass:torus"), "{error:?}");
    assert!(
        error.message.contains("number expected, got nil"),
        "{error:?}"
    );

    let error = draw_error("pipeline.math.lerp(1, 2)");
    assert!(error.message.contains("pipeline.math.lerp"), "{error:?}");
    assert_eq!(error.line, Some(2));

    let error = draw_error("pass:pop()");
    assert_eq!(error.message, "script:2: pass:pop: no matching pass:push");
}

#[test]
fn errors_inside_surface_functions_point_into_them() {
    let error = draw_error(
        "pass:surface(function(u, v)
           if v > 0.5 then error('deep') end
           return u, v, 0
         end)",
    );
    assert_eq!(error.line, Some(3), "{error:?}");
    let error = draw_error("pass:surface(function(u, v) return u, v end)");
    assert!(
        error
            .message
            .contains("must return three finite numbers, got 0, 0, nil"),
        "{error:?}"
    );
    let error =
        draw_error("pass:surface(function(u, v) pass:sphere(0, 0, 0, 1) return u, v, 0 end)");
    assert!(
        error.message.contains("more than 2097152 vertices"),
        "{error:?}"
    );
}

#[test]
fn errors_do_not_poison_the_state() {
    let mut runtime = eval(
        "if pipeline.timeline.getTime() > 5 then error('late') end
         pass:push()
         pass:sphere(0, 0, 0, 1)",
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
    let mut runtime = eval("pass:sphere(0, 0, 0, 1)");
    assert!(runtime.frame(0.0).is_ok());
}

#[test]
fn the_state_is_sandboxed() {
    let mut runtime = eval(
        "for _, name in ipairs({ 'io', 'os', 'debug', 'package', 'require', 'dofile', 'loadfile', 'module' }) do
           if _G[name] ~= nil then error(name .. ' is available') end
         end
         assert(string and table and math and coroutine)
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
         function pipeline.draw(pass) print('t =', pipeline.timeline.getTime()) end",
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
         function pipeline.draw(pass)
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
        "pass:setColor(0xff8000) pass:sphere(0, 0, 0, 1)
         pass:setColor(0.1, 0.2, 0.3) pass:sphere(0, 0, 0, 1)
         pass:setColor(0x0000ff, 0.5) pass:sphere(0, 0, 0, 1)
         pass:setColor(1, 1, 1, 0.25) pass:sphere(0, 0, 0, 1)",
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
        draw_error("pass:setColor(0x1000000)")
            .message
            .contains("0xRRGGBB")
    );
    assert!(
        draw_error("pass:setColor(0.5)")
            .message
            .contains("0xRRGGBB")
    );
    assert!(
        draw_error("pass:setColor(1, nil, 1)")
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
        "pass:push()
           pass:translate(3, 0, 0)
           pass:scale(2)
           pass:sphere(0, 0, 0, 1)
         pass:pop()
         pass:push()
           pass:rotate(math.pi / 2, 0, 0, 1)
           pass:translate(2, 0, 0)
           pass:sphere(0, 0, 0, 1)
         pass:pop()
         pass:translate(0, 0, 5)
         pass:origin()
         pass:scale(1, 2, 3)
         pass:sphere(0, 0, 0, 1)",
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
        draw_error("pass:rotate(1, 0, 0, 0)")
            .message
            .contains("axis must not be zero")
    );
    assert!(
        draw_error("for i = 1, 65 do pass:push() end")
            .message
            .contains("stack is full")
    );
}

#[test]
fn mirrored_closed_surfaces_still_face_outwards() {
    let mut runtime = eval("pass:scale(-1, 1, 1) pass:torus(0, 0, 0, 1, 0.25)");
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
        "pass:surface(function(u, v)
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
            "pass:surface(function(u, v) return u, v, 0 end, {opts})"
        ));
        assert!(error.message.contains(needle), "{opts}: {error:?}");
    }
}

#[test]
fn labels() {
    let mut runtime = eval("pass:label(0.1, 0.9, 'a') pass:label(0.5, 0.5, 42)");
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
         function pipeline.draw(pass) pass:sphere(0, 0, 0, radius) end",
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
