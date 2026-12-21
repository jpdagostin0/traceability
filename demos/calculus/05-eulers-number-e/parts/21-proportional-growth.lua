-- A population whose growth is proportional to its size: the doubling pi
-- creatures again (the video shows the population here; this reuses
-- DoublingPopulation's grid).
--
-- Adapted from 3Blue1Brown's "What's so special about Euler's number e?"
-- (_2017/eoc/chapter5.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local P = require 'parts.population'

return function(scene)
  scene:section('Rate proportional to size', { source = 716 })
  scene:clear()
  local p = P.new()
  -- The video replays DoublingPopulation's M(t) = 2^t with a small
  -- GraphOfTwoToT (labelled M(t) = 2^t) cut in beneath it.
  local equation = m.Tex('M(', 't', ')', '=', '2^', 't')
  equation:scale(1.2):to_corner(m.UL)
  equation[2]:set_color(P.time_color)
  equation[6]:set_color(P.time_color)
  local axes = m.GraphAxes({
    x_axis_label = '$t$', y_axis_label = '$M$', x_labeled_nums = { 1, 2, 3, 4, 5, 6 },
    y_labeled_nums = { 8, 16, 24, 32 }, x_max = 6, y_min = 0, y_max = 32, y_tick_frequency = 2,
    graph_origin = m.DOWN * 2.5 + m.LEFT * 5,
  })
  local graph = axes:get_graph(function(t) return 2 ^ t end, { color = m.BLUE_C, x_range = { -1, 5 } })
  local graph_label = axes:get_graph_label(graph, 'M(t) = 2^t', { direction = m.LEFT })
  local inset = m.VGroup(axes, graph, graph_label)
  inset:set_width(4.6)
  inset:next_to(equation, m.DOWN, m.LARGE_BUFF, m.LEFT)
  p.t_expression = m.Tex('t', '=', '\\text{Time (in days)}')
  p.t_expression:to_corner(m.UR)
  p.t_expression[1]:set_color(P.time_color)
  p.time_mob = p.t_expression[3]
  scene:play(m.Write(equation), m.FadeIn(p.t_expression), m.FadeIn(inset))
  P.reset(scene, p)
  for _ = 1, p.num_days do P.let_one_day_pass(scene, p, 2) end
  scene:wait()
end
