-- GraphSPlusC: moving the graph of s(t) up and down leaves every slope as
-- it was: s(t) = 4t^2 - 1/3 t^3 + C.
--
-- Adapted from 3Blue1Brown's "Integration and the fundamental theorem of
-- calculus" (_2017/eoc/chapter8.py of github.com/3b1b/videos). CC BY-NC-SA
-- 4.0, see demos/LICENSE.
local m = require 'manim'
local V = require 'parts.velocity'

return function(scene)
  scene:section('Shifting s(t) keeps its slopes', { source = 765 })
  scene:clear()
  -- GraphDistanceVsTime's axes.
  local axes = m.GraphAxes({
    y_min = 0, y_max = 100, y_axis_height = 6, y_tick_frequency = 10, y_labeled_nums = { 10, 20, 30, 40, 50, 60, 70, 80, 90 },
    y_axis_label = 'Distance', x_min = -1, x_max = 9, x_axis_width = 9, x_tick_frequency = 1,
    x_labeled_nums = { 1, 2, 3, 4, 5, 6, 7, 8 }, x_axis_label = '$t$', graph_origin = m.DOWN * 2.5 + m.LEFT * 5,
  })
  scene:add(axes)
  local graph = axes:get_graph(V.s_func, { color = V.DISTANCE_COLOR, x_range = { 0, 8 } })
  local tangent = axes:get_secant_slope_group(6, graph, { dx = 0.01, secant_line_color = m.YELLOW,
    secant_line_length = 4 }).secant_line
  local v_line = axes:get_vertical_line_to_graph(6, graph, { line_class = m.DashedLine, color = m.WHITE, stroke_width = 2 })
  v_line:scale(2)
  local full_label = m.Tex('s(t) = 4t^2 - \\frac{1}{3}t^3', '+C')
  local graph_label, plus_C = full_label[1], full_label[2]
  plus_C:set_color(m.YELLOW)
  full_label:next_to(graph:get_end(), m.DOWN)
  full_label:to_edge(m.RIGHT)

  scene:play(m.Create(graph))
  scene:play(m.FadeIn(graph_label))
  scene:wait()
  scene:play(graph:animate({ run_time = 2, rate_func = m.there_and_back }):shift(m.UP))
  scene:play(m.Create(tangent))
  local moving = m.VGroup(graph, tangent)
  scene:play(m.Create(v_line))
  scene:play(moving:animate({ run_time = 4, rate_func = m.there_and_back }):shift(m.DOWN * 2))
  scene:play(m.Write(plus_C))
  scene:play(moving:animate({ run_time = 4, rate_func = m.there_and_back }):shift(m.UP * 2))
  scene:wait()
end
