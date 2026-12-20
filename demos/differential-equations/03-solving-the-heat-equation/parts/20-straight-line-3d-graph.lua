-- StraightLine3DGraph (_2019/diffyq/part3/temperature_graphs.py): the
-- straight-line temperature T(x, t) = c x, constant in time: its surface is
-- a tilted plane and every time slice is the same line.
--
-- Adapted from 3Blue1Brown's "Solving the heat equation | DE3"
-- (github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local H = require 'parts.heat'
local TG = require 'parts.temperature-graph'

return function(scene)
  H.begin(scene, 'A straight line', 432, { three_d = true })
  local c = 1.2
  local function func(x) return c * x end
  local cfg = TG.config({ z_min = 0, z_max = 10, z_unit = 0.5 })
  local axes = TG.get_three_d_axes(cfg)
  axes:add(axes.input_plane)
  axes:shift(m.IN * 2 + m.UP)
  local surface = TG.get_surface(axes, function(x) return func(x) end)
  local t_tracker = m.ValueTracker(0)
  local opacity = m.ValueTracker(0)
  local plane = TG.get_const_time_plane(axes, t_tracker, { opacity = opacity })
  local initial_graph = m.always_redraw(function()
    return TG.get_time_slice_graph(axes, function(x) return func(x) end, t_tracker:get_value(), { stroke_width = 3, span = 4 })
  end)

  scene:set_camera_orientation({ phi = 80 * H.DEG, theta = -100 * H.DEG, zoom = 0.85, focus = { 3, 5, 1.5 } })
  scene:begin_ambient_camera_rotation(0.02)
  scene:add(axes, initial_graph)
  scene:play(m.FadeTransform(TG.get_initial_state_graph(axes, func, { stroke_width = 3, span = 4 }), surface))
  scene:wait()
  scene:play(m.ChangeValue(opacity, 0.2, { run_time = 1 }),
    m.ChangeValue(t_tracker, 10, { rate_func = m.linear, run_time = 10 }))
  scene:stop_ambient_camera_rotation()
end
