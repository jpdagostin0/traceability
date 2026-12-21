-- AverageOfSineStart: sin x over half its period, 0 to pi, and its average
-- height, a dashed line sliding across the arch.
--
-- Adapted from 3Blue1Brown's "What does area have to do with slope?"
-- (_2017/eoc/chapter9.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local S = require 'parts.sine'

return function(scene)
  scene:section('The average height of sin x', { source = 33 })
  scene:clear()
  local s = S.new()
  S.setup_axes(scene, s)
  S.add_graph(scene, s)

  -- ask_about_average
  local half_period_graph = S.graph_portion(s)
  local question = m.TexText('Average height?')
  question:to_edge(m.UP)
  local arrow = m.Arrow(question:get_bottom(), half_period_graph:get_top(), { color = m.YELLOW_C })
  local midpoint = (s.bounds[1] + s.bounds[2]) / 2
  local v_line = S.v_line(s, midpoint, s.graph, { line_class = m.DashedLine, color = m.WHITE })
  scene:play(m.FadeIn(half_period_graph))
  scene:play(m.Write(question, { run_time = 2 }), m.Create(arrow))
  scene:play(m.Create(v_line))
  for _, bound in ipairs({ s.bounds[1], s.bounds[2], midpoint }) do
    scene:play(S.v_line_change(s, v_line, bound, { run_time = 3 }))
  end
end
