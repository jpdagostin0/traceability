//! FourierCirclesScene: the vector clock, rotating vectors, circles, the
//! drawn path and coefficients of a path.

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
fn vector_clock_runs_through_plays_and_waits() {
    let logs = run(r#"
        local scene = m.Scene()
        local clock = m.VectorClock(scene, { rate = 0.5 })
        scene:wait(2)
        clock:suspend_updating()
        scene:wait(1)
        clock:resume_updating()
        scene:play(clock:animate_to(0), { run_time = 2 })
        clock:set_value(3)
        scene:wait(1)
        local function at(t) return string.format('%.2f', clock:get_value(t)) end
        print(at(0), at(1), at(2), at(2.5), at(3), at(4.99), at(5.5), at(6))
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "0.00\t0.50\t1.00\t1.00\t1.00\t0.00\t3.25\t3.50");
}

#[test]
fn rotating_vectors_follow_the_clock_and_find_path_coefficients() {
    let logs = run(r#"
        local scene = m.Scene()
        local fc = m.FourierCirclesScene(scene, { n_vectors = 5, slow_factor = 0.25 })
        local freqs = fc:get_freqs()
        print(table.concat(freqs, ' '))
        -- A circle of radius 2 traced once anticlockwise: c_1 = 2, the rest 0.
        local circle = m.Circle({ radius = 2 })
        local cs = fc:get_coefficients_of_path(circle, { n_samples = 400 })
        local parts = {}
        for i, c in ipairs(cs) do parts[i] = string.format('%.2f', math.sqrt(c[1] ^ 2 + c[2] ^ 2)) end
        print(table.concat(parts, ' '))
        local vectors = fc:get_rotating_vectors({ coefficients = cs })
        local circles = fc:get_circles(vectors)
        local path = fc:get_drawn_path(vectors)
        scene:add(vectors, circles, path)
        scene:wait(1)
        scene:play(m.FadeOut(vectors[2]))
        scene:wait(1)
        local function tip(t)
          return scene:evaluate(t, function()
            local e = vectors:get_end()
            return string.format('%.2f %.2f', e[1] + 0.001, e[2] + 0.001)
          end)
        end
        -- A quarter turn per second at slow factor 0.25.
        print(tip(0), tip(1), tip(2))
        local seen = {}
        local pass = setmetatable({}, { __index = function(_, k)
          return function(_, ...) seen[k] = (seen[k] or 0) + 1 end
        end })
        scene:draw(pass, 0.5)
        print(seen.arrow or 0, (seen.polyline or 0) > 5)
        seen = {}
        scene:draw(pass, 1.5)
        print(seen.arrow or 0)
        seen = {}
        scene:draw(pass, 2.5)
        print(seen.arrow or 0)
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "0 1 -1 2 -2");
    assert_eq!(logs[1], "0.00 2.00 0.00 0.00 0.00");
    assert_eq!(logs[2], "2.00 0.00\t0.00 2.00\t-2.00 0.00");
    // Only the c_1 vector has length; it fades over the play, then is gone.
    assert_eq!(logs[3], "1\ttrue");
    assert_eq!(logs[4], "1");
    assert_eq!(logs[5], "0");
}

#[test]
fn coefficients_morph_and_copies_follow_their_vector() {
    let logs = run(r#"
        local scene = m.Scene()
        local fc = m.FourierCirclesScene(scene, { n_vectors = 3, slow_factor = 0 })
        local vectors = fc:get_rotating_vectors({ coefficients = { 1, 0, 0 } })
        local copy = vectors:get_vector_copy(1, m.vec(5, 5, 0), { scale = 0.5 })
        scene:add(vectors, copy)
        scene:play(vectors:morph_to({ 0, { 0, 2 }, 0 }), { run_time = 2, rate_func = m.linear })
        local function ends(t)
          return scene:evaluate(t, function()
            local e = vectors:get_end()
            return string.format('%.2f %.2f', e[1], e[2])
          end)
        end
        print(ends(0), ends(1), ends(2))
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "1.00 0.00\t0.50 1.00\t0.00 2.00");
}
