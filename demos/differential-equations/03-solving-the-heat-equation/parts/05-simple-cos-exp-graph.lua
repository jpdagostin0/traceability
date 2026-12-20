-- SimpleCosExpGraph (_2019/diffyq/part3/temperature_graphs.py): a cosine
-- temperature graph, the surface 2 cos(1.5 x) e^{-0.1 * 1.5^2 t} growing
-- back over time, and the time slice sweeping along it.
--
-- Adapted from 3Blue1Brown's "Solving the heat equation | DE3"
-- (github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local H = require 'parts.heat'
local TG = require 'parts.temperature-graph'

local cos, exp = math.cos, math.exp

local P = {}

function P.cos_exp(x, t, A, omega, k)
  A, omega, k = A or 2, omega or 1.5, k or 0.1
  return A * cos(omega * x) * exp(-k * omega * omega * t)
end

function P.run(scene)
  H.begin(scene, 'A cosine solution', 134, { three_d = true })
  local axes = TG.get_three_d_axes()
  local function f(x, t) return P.cos_exp(x, t) end
  local cos_graph = TG.get_initial_state_graph(axes, function(x) return f(x, 0) end)

  scene:set_camera_orientation({ phi = 80 * H.DEG, theta = -80 * H.DEG, zoom = 0.75, focus = { 3, 4, 0 } })
  scene:begin_ambient_camera_rotation(0.01)
  scene:add(axes)
  scene:play(m.Create(cos_graph))
  local v_max = m.ValueTracker(0)
  local surface = m.always_redraw(function() return TG.get_surface(axes, f, { v_max = v_max:get_value() }) end)
  scene:add(surface)
  scene:play(m.ChangeValue(v_max, 10, { run_time = 3 }))

  -- The slice and its plane sweep back in time (the video cuts the
  -- sweep short).
  local t_tracker = m.ValueTracker(0)
  local slice = m.always_redraw(function() return TG.get_time_slice_graph(axes, f, t_tracker:get_value()) end)
  local plane = TG.get_const_time_plane(axes, t_tracker, { opacity = 0.1 })
  scene:add(plane, slice)
  scene:play(m.ChangeValue(t_tracker, 3, { rate_func = m.linear }), m.VFadeIn(plane), { run_time = 3 })
  scene:stop_ambient_camera_rotation()
end

return setmetatable(P, { __call = function(_, scene) return P.run(scene) end })
