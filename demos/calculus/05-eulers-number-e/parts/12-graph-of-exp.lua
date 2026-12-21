-- GraphOfExp: the graph of e^t, whose slope at every point equals its
-- height: slope e^1 at t = 1, sliding to e^2 at t = 2.
--
-- Adapted from 3Blue1Brown's "What's so special about Euler's number e?"
-- (_2017/eoc/chapter5.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Slope equals height', { source = 515 })
  scene:clear()
  local example_inputs = { 1, 2 }
  local axes = m.GraphAxes({ x_min = -3, x_max = 3, x_tick_frequency = 1, x_axis_label = '$t$',
    x_labeled_nums = { -3, -2, -1, 0, 1, 2, 3 }, x_axis_width = 11, graph_origin = m.DOWN * 2 + m.LEFT })
  scene:add(axes)
  local graph = axes:get_graph(math.exp, { x_range = { -3, math.log(10.5) }, color = m.BLUE })
  local graph_label = axes:get_graph_label(graph, 'e^t', { direction = m.LEFT })
  graph_label:shift(m.LEFT * m.MED_SMALL_BUFF)
  local ss_group = axes:get_secant_slope_group(example_inputs[1], graph, { dx = 0.01, dx_label = 'dt',
    df_label = 'd(e^t)', secant_line_color = m.YELLOW })
  local v_lines, height_labels, slope_labels = {}, {}, {}
  for k, x in ipairs(example_inputs) do
    v_lines[k] = axes:get_vertical_line_to_graph(x, graph, { color = m.WHITE })
    height_labels[k] = m.Tex(string.format('e^%d', x)):next_to(v_lines[k], m.RIGHT, m.SMALL_BUFF)
    slope_labels[k] = m.TexText(string.format('Slope = $e^%d$', x))
    slope_labels[k]:next_to(v_lines[k]:get_top(), m.UR):shift(m.RIGHT * (0.7 / x))
  end
  scene:play(m.Create(graph, { run_time = 2 }),
    m.Write(graph_label, { run_time = 2, rate_func = m.squish_rate_func(m.smooth, 0.5, 1) }))
  scene:wait()
  scene:play(m.Create(ss_group))
  scene:play(m.Write(slope_labels[1]))
  scene:play(m.Create(v_lines[1]))
  scene:play(m.Write(height_labels[1]))
  scene:wait(2)
  local added = {}
  for _, pair in ipairs({ slope_labels, v_lines, height_labels }) do
    added[#added + 1] = m.Transform(pair[1], pair[2], { path_arc = math.pi / 6, run_time = 2 })
  end
  scene:animate_secant_slope_group_change(ss_group, { target_x = example_inputs[2], run_time = 2,
    added_anims = added })
  scene:wait(2)
end
