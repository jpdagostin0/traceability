-- GivenDistanceWhatIsVelocity and DerivativeOfDistance, as chapter 2
-- showed them: the graph of a distance function, the slope of its tangent,
-- and the velocity graph that the slopes make.
--
-- Adapted from 3Blue1Brown's "Integration and the fundamental theorem of
-- calculus" (_2017/eoc/chapter8.py of github.com/3b1b/videos). CC BY-NC-SA
-- 4.0, see demos/LICENSE.
local m = require 'manim'
local V = require 'parts.velocity'

return function(scene)
  scene:section('The derivative of distance is velocity', { source = 119 })
  scene:clear()
  -- GraphCarTrajectory's axes and s(t) = 100 smooth(t / 10).
  local axes = m.GraphAxes({
    x_min = 0, x_max = 10, x_labeled_nums = { 1, 2, 3, 4, 5, 6, 7, 8, 9, 10 }, x_axis_label = 'Time (seconds)',
    y_min = 0, y_max = 110, y_tick_frequency = 10, y_labeled_nums = { 20, 40, 60, 80, 100 },
    y_axis_label = 'Distance traveled (meters)', graph_origin = m.DOWN * 2.5 + m.LEFT * 5,
  })
  local s = function(t) return 100 * m.smooth(t / 10) end
  local graph = axes:get_graph(s, { x_range = { 0, 10 }, color = V.DISTANCE_COLOR })
  local label = axes:get_graph_label(graph, 's(t)', { x_val = 10, direction = m.LEFT })
  scene:add(axes)
  scene:play(m.Create(graph, { rate_func = m.linear, run_time = 2 }), m.Write(label))
  -- show_tangent_line
  local function tangent_at(t)
    local group = axes:get_secant_slope_group(t, graph, { dx = 0.01, secant_line_length = 3,
      secant_line_color = m.YELLOW })
    return group.secant_line
  end
  local line = tangent_at(2)
  scene:play(m.Create(line))
  scene:play(m.UpdateFromAlphaFunc(line, function(l, a) l:become(tangent_at(2 + 6 * a)) end, { run_time = 3 }))
  -- show_velocity_graph
  local v_graph = axes:get_derivative_graph(graph, { color = V.VELOCITY_COLOR })
  v_graph:stretch(4, 2, { about_point = axes:c2p(0, 0) })
  local v_label = m.Tex('v(t)'):set_color(V.VELOCITY_COLOR):next_to(axes:c2p(5, 60), m.UR, m.SMALL_BUFF)
  scene:play(m.Create(v_graph, { run_time = 2 }), m.FadeOut(line))
  scene:play(m.Write(v_label))
  scene:wait()
end
