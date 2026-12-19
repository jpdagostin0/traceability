-- GraphOfTwoToT: the graph of M(t) = 2^t with a secant shrinking from a
-- one-day step to a tiny dt, the height 2^3 at t = 3, and the slope
-- 2^t (0.6931...), followed as t varies.
--
-- Adapted from 3Blue1Brown's "What's so special about Euler's number e?"
-- (_2017/eoc/chapter5.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('The graph of 2^t', { source = 359 })
  scene:clear()
  local axes = m.GraphAxes({
    x_axis_label = '$t$', y_axis_label = '$M$', x_labeled_nums = { 1, 2, 3, 4, 5, 6 },
    y_labeled_nums = { 8, 16, 24, 32 }, x_max = 6, y_min = 0, y_max = 32, y_tick_frequency = 2,
    graph_origin = m.DOWN * 2.5 + m.LEFT * 5,
  })
  scene:add(axes)
  local example_t = 3
  local graph = axes:get_graph(function(t) return 2 ^ t end, { color = m.BLUE_C, x_range = { -1, 5 } })
  local graph_label = axes:get_graph_label(graph, 'M(t) = 2^t', { direction = m.LEFT })

  local function get_label_group(t, use_t)
    local v_line = axes:get_vertical_line_to_graph(t, graph, { color = m.YELLOW })
    local brace = m.Brace(v_line, m.RIGHT)
    local exp = use_t and 't' or string.format('%d', math.floor(t))
    local height_label = brace:get_tex('2^', '{' .. exp .. '}')
    local ss_group = axes:get_secant_slope_group(t, graph, { dx = 0.01, df_label = 'dM', dx_label = 'dt',
      dx_line_color = m.GREEN, secant_line_color = m.RED })
    local slope_label = m.Tex('\\text{Slope}', '=', '2^', '{' .. exp .. '}', string.format('(%.7f\\dots)', math.log(2)))
    slope_label:next_to(ss_group.secant_line:point_from_proportion(0.65), m.DR, 0)
    slope_label:set_color_by_tex('Slope', m.RED)
    if use_t then
      height_label[2]:set_color(m.YELLOW)
      slope_label[4]:set_color(m.YELLOW)
    end
    local group = m.VGroup(v_line, brace, height_label, ss_group, slope_label)
    group.v_line, group.brace, group.height_label, group.ss_group, group.slope_label =
      v_line, brace, height_label, ss_group, slope_label
    return group
  end

  local label_group = get_label_group(example_t)
  local ss_group = label_group.ss_group
  axes:animate_secant_slope_group_change(scene, ss_group, { target_dx = 1, run_time = 0 })

  -- Draw graph and revert to tangent
  scene:play(m.Create(graph))
  scene:play(m.Write(graph_label))
  scene:wait()
  scene:play(m.Write(ss_group))
  scene:wait()
  for _, target_dx in ipairs({ 0.01, 1, 0.01 }) do
    axes:animate_secant_slope_group_change(scene, ss_group, { target_dx = target_dx })
    scene:wait()
  end

  -- Mark up with values
  scene:section('Slope = 2^t (0.6931...)', { source = 375 })
  local height_label, slope_label = label_group.height_label, label_group.slope_label
  scene:play(m.Create(label_group.v_line))
  scene:play(m.GrowFromCenter(label_group.brace), m.Write(height_label, { run_time = 1 }))
  scene:wait()
  scene:play(m.FadeIn(slope_label, { run_time = 4, lag_ratio = 0.5 }),
    m.ReplacementTransform(height_label:copy(), m.VGroup(slope_label[3], slope_label[4])))
  scene:wait()

  -- Vary value
  local threes = m.VGroup(height_label[2], slope_label[4])
  local ts = m.VGroup()
  for _, three in ipairs(threes.submobjects) do
    ts:add(m.Tex('t'):set_color(m.YELLOW):scale(0.75):move_to(three))
  end
  scene:play(m.Transform(threes, ts))
  scene:remove(label_group)
  local live = get_label_group(example_t, true)
  scene:add(live)
  local alt_example_t = example_t + 1
  local function update(group, alpha)
    group:become(get_label_group(example_t + (alt_example_t - example_t) * alpha, true))
  end
  scene:play(m.UpdateFromAlphaFunc(live, update, { run_time = 3 }))
  scene:play(m.UpdateFromAlphaFunc(live, update,
    { run_time = 3, rate_func = function(t) return 1 - 1.5 * m.smooth(t) end }))
end
