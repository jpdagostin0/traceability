//! `Transform` aligns families as manim does (submobject by submobject,
//! padding the shorter list by splitting pieces), not by flat leaf order,
//! and options given to `play` (`path_arc`) apply to every animation.

use pipeline_script::Runtime;

fn logs(body: &str) -> Vec<String> {
    let mut runtime = Runtime::new();
    let source = format!("local m = require 'manim'\n{body}\nfunction pipeline.draw() end");
    runtime
        .load(&source)
        .unwrap_or_else(|e| panic!("{e}\n{source}"));
    runtime.take_logs()
}

#[test]
fn transform_pairs_submobjects_by_structure() {
    // Flat order would pair the first `b` with the second `a'`.
    let logs = logs(
        r#"
        local scene = m.Scene()
        local function t(s) return m.Text(s) end
        local mob = m.VGroup(m.VGroup(t('a')), m.VGroup(t('b'), t('b')))
        local target = m.VGroup(m.VGroup(t('A'), t('A')), m.VGroup(t('B')))
        scene:add(mob)
        scene:play(m.Transform(mob, target))
        local function texts(g)
          local out = {}
          for _, leaf in ipairs(g:family_leaves()) do out[#out + 1] = leaf.text end
          return table.concat(out, ',')
        end
        print(texts(mob[1]), texts(mob[2]), texts(mob))
        "#,
    );
    // Group 1's `a` becomes an `A` and splits off the other (a new piece
    // right after it, as manim's add_n_more_submobjects); both `b`s become
    // the one `B`.
    assert_eq!(logs, ["A,A\tB,B\tA,A,B,B"]);
}

#[test]
fn a_mobject_with_points_joins_a_group_as_its_first_piece() {
    let logs = logs(
        r#"
        local scene = m.Scene()
        local sq = m.Square()
        scene:add(sq)
        scene:play(m.Transform(sq, m.VGroup(m.Circle():shift(m.LEFT), m.Circle():shift(m.RIGHT))))
        local leaves = sq:family_leaves()
        local function mid_x(leaf)
          local lo, hi = math.huge, -math.huge
          for i = 1, #leaf.points, 3 do lo, hi = math.min(lo, leaf.points[i]), math.max(hi, leaf.points[i]) end
          return (lo + hi) / 2
        end
        print(#leaves, string.format('%.2f %.2f', mid_x(leaves[1]), mid_x(leaves[2])))
        "#,
    );
    assert_eq!(logs, ["2\t-1.00 1.00"]);
}

#[test]
fn same_structure_transforms_pair_in_order() {
    let logs = logs(
        r#"
        local scene = m.Scene()
        local g = m.VGroup(m.Dot(m.LEFT), m.Dot(m.RIGHT))
        scene:add(g)
        local target = g:copy():shift(m.UP)
        scene:play(m.Transform(g, target))
        print(string.format('%.2f %.2f %.2f', g[1]:get_center()[1], g[2]:get_center()[1], g[1]:get_center()[2]))
        "#,
    );
    assert_eq!(logs, ["-1.00 1.00 1.00"]);
}

#[test]
fn play_options_apply_to_every_animation() {
    let logs = logs(
        r#"
        local scene = m.Scene()
        local a, b = m.Dot(m.LEFT), m.Dot(m.LEFT + 2 * m.DOWN)
        scene:add(a, b)
        local shared_opts = { run_time = 2 }
        scene:play(m.Transform(a, m.Dot(m.RIGHT), shared_opts), m.Transform(b, m.Dot(m.RIGHT + 2 * m.DOWN), shared_opts),
          { path_arc = math.pi, rate_func = m.linear })
        local ya, yb = scene:evaluate(1, function() return a:get_center()[2], b:get_center()[2] end)
        print(string.format('%.2f %.2f', math.abs(ya), math.abs(yb + 2)), tostring(shared_opts.path_arc))
        scene:play(m.Transform(a, m.Dot(m.LEFT)), { rate_func = m.linear })
        print(string.format('%.2f', scene:evaluate(2.5, function() return a:get_center()[2] end)))
        "#,
    );
    // Half way along a half-turn arc both dots are 1 unit off their line;
    // the shared option table is left alone; a play without path_arc is straight.
    assert_eq!(logs, ["1.00 1.00\tnil", "0.00"]);
}
