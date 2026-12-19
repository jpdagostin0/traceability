-- PlotVelocity: the speedometer read every second, the readings plotted
-- over time, and the curve v(t) = t(8 - t) through them.
--
-- Adapted from 3Blue1Brown's "Integration and the fundamental theorem of
-- calculus" (_2017/eoc/chapter8.py of github.com/3b1b/videos). CC BY-NC-SA
-- 4.0, see demos/LICENSE.
local m = require 'manim'
local V = require 'parts.velocity'

return function(scene)
  scene:section('Plotting the velocity', { source = 90 })
  scene:clear()
  local axes = V.axes()
  scene:play(m.Create(axes, { run_time = 2 }))

  -- add_speedometer
  local speedometer = m.Speedometer()
  speedometer:next_to(axes.y_axis_label_mob, m.RIGHT, m.LARGE_BUFF)
  speedometer:to_edge(m.UP)
  scene:play(m.DrawBorderThenFill(speedometer, { lag_ratio = 0.5, rate_func = m.linear }))

  -- plot_points
  local dots, intro = m.VGroup(), {}
  for t = 0, 8 do
    local dot = m.Dot(axes:c2p(t, V.v_func(t)), { radius = 0.07, color = V.VELOCITY_COLOR })
    dots:add(dot)
    local probe = speedometer:copy():move_needle_to_velocity(V.v_func(t))
    local pre_dot = dot:copy():move_to(probe:get_needle_tip())
    pre_dot:set_fill(m.YELLOW, 0)
    intro[#intro + 1] = pre_dot:animate({ run_time = 0.1 }):set_fill(m.YELLOW, 1)
    intro[#intro + 1] = m.ReplacementTransform(pre_dot, dot, { run_time = 0.9 })
  end
  intro[#intro + 1] = { rate_func = m.linear }
  local final = speedometer:copy():move_needle_to_velocity(V.v_func(4))
  scene:play(m.Succession(unpack(intro)),
    m.RotateNeedle(speedometer, final:get_needle_angle() - speedometer:get_needle_angle(),
      { rate_func = m.squish_rate_func(function(t) return V.v_rate_func(t) end, 0, 0.95) }),
    { run_time = 5 })
  scene:wait()

  -- draw_curve
  scene:section('A function for the velocity', { source = 98 })
  local graph, label = V.get_v_graph_and_label(axes)
  scene:play(m.Create(graph, { run_time = 3 }))
  scene:play(m.Write(label))
  scene:wait()
end
