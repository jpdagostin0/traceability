//! Marks and number animations (marks.lua): Cross, Underline, FlashAround,
//! ShowIncreasingSubsets, ChangeDecimalToValue.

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
fn cross_and_underline_span_the_mobject() {
    let logs = run(r#"
        local sq = m.Square({ side_length = 2 })
        local cross = m.Cross(sq)
        local s, e = cross[1]:get_start(), cross[1]:get_end()
        print(cross:len(), s[1], s[2], e[1], e[2])
        local u = m.Underline(sq)
        print(string.format('%.1f %.1f %.1f', u:get_start()[1], u:get_end()[1], u:get_start()[2]))
        function pipeline.draw() end
    "#);
    assert_eq!(logs[0], "2\t-1\t1\t1\t-1");
    assert_eq!(logs[1], "-1.0 1.0 -1.1");
}

#[test]
fn subsets_appear_one_by_one_and_flash_goes_away() {
    let logs = run(r#"
        local scene = m.Scene()
        local g = m.VGroup(m.Dot(), m.Dot(m.RIGHT), m.Dot(m.LEFT), m.Dot(m.UP))
        scene:play(m.ShowIncreasingSubsets(g, { run_time = 4 }))
        local box = m.Square()
        scene:add(box)
        scene:play(m.FlashAround(box))
        local function shown(t)
          return scene:evaluate(t, function()
            local n = 0
            for _, d in ipairs(g.submobjects) do
              local s = d:get_family()[1]
              if (s.fill_opacity or 1) > 0 then n = n + 1 end
            end
            return n
          end)
        end
        print(shown(4.5), #scene.mobjects)
        scene:install()
    "#);
    assert_eq!(logs[0], "4\t2");
}

#[test]
fn decimals_count_to_their_value() {
    let logs = run(r#"
        local scene = m.Scene()
        local d = m.DecimalNumber(1)
        scene:add(d)
        scene:play(m.ChangeDecimalToValue(d, 3, { run_time = 2, rate_func = m.linear }))
        print(d.value)
        scene:install()
    "#);
    assert_eq!(logs[0], "3");
}

#[test]
fn frame_time_drives_redraws() {
    let logs = run(r#"
        local scene = m.Scene()
        print(m.frame_time(-1))
        local dot = m.always_redraw(function() return m.Dot(m.RIGHT * m.frame_time(0)) end)
        scene:add(dot)
        scene:wait(4)
        print(scene:evaluate(2.5, function() return dot:get_center()[1] end))
        scene:install()
    "#);
    assert_eq!(logs[0], "-1");
    assert_eq!(logs[1], "2.5");
}
