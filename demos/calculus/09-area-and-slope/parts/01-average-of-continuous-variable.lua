-- AverageOfContinuousVariable: a graph f(x) between two dashed bounds and
-- the question of its average value, a yellow line sliding between them.
--
-- Adapted from 3Blue1Brown's "What does area have to do with slope?"
-- (_2017/eoc/chapter9.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local S = require 'parts.sine'

return function(scene)
  scene:section('The average of a continuous variable', { source = 15 })
  scene:clear()
  local s = { axes = m.GraphAxes(), bounds = { 1, 7 }, bound_colors = { m.RED, m.GREEN } }
  local axes = s.axes
  scene:add(axes)
  local graph = axes:get_graph(function(x) return 0.1 * x * (x - 3) * (x - 6) + 4 end, { color = m.BLUE })
  local graph_label = axes:get_graph_label(graph, 'f(x)', { direction = m.RIGHT })
  graph_label:shift_onto_screen()
  local boundary_lines = m.VGroup()
  for i, x in ipairs(s.bounds) do
    boundary_lines:add(axes:get_vertical_line_to_graph(x, graph, { line_class = m.DashedLine, color = s.bound_colors[i] }))
  end
  local v_line = S.v_line(s, s.bounds[1], graph, { color = m.YELLOW })
  local question = m.TexText('What is the average \\\\ value of $f(x)$?')
  question:next_to(boundary_lines, m.UP)

  scene:play(m.Create(graph), m.Write(graph_label))
  scene:play(m.Create(boundary_lines))
  scene:play(m.FadeIn(question, { run_time = 2, lag_ratio = 0.5 }))
  scene:play(m.Create(v_line))
  for i = #s.bounds, 1, -1 do
    scene:play(S.v_line_change(s, v_line, s.bounds[i], { run_time = 3 }))
    scene:wait()
  end
  scene:wait()
end
