-- SineWaveScaledByExp (_2019/diffyq/part3/temperature_graphs.py): the sine
-- temperature graph slides back in time, shrinking by e^{-alpha t}; its
-- surface and time slices fill in, and the red curve over x = pi/2 shows
-- the exponential decay.
--
-- Adapted from 3Blue1Brown's "Solving the heat equation | DE3"
-- (github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local H = require 'parts.heat'
local TG = require 'parts.temperature-graph'

local PI = math.pi
local sin, exp, ceil = math.sin, math.exp, math.ceil

local K = 0.3

local P = {}

function P.sin_exp(x, t) return sin(x) * exp(-K * t) end

function P.camera() return { phi = 80 * H.DEG, theta = -25 * H.DEG, zoom = 0.7, focus = { 3, 4, 0 } } end

--- Everything the class leaves on screen (GiantCross is laid over it).
function P.build_end_state()
  local cfg = TG.config({ z_min = -1.5, z_max = 1.5, z_unit = 2, z_tick = 0.5 })
  local axes = TG.get_three_d_axes(cfg, { include_numbers = true })
  local zs = m.VGroup()
  for z = -1, 1 do zs:add(m.Tex(tostring(z), { font_size = 26 }):move_to(axes:c2p(0, 0, z) + m.vec(-0.35, 0, 0))) end
  axes.z_axis:add(zs)
  local plane = axes.input_plane
  plane.surface:set_fill(nil, 0.25)
  return axes, plane
end

function P.run(scene)
  H.begin(scene, 'A sine wave scaled by an exponential', 327, { three_d = true })
  local axes, input_plane = P.build_end_state()
  scene:add(input_plane, axes)
  scene:set_camera_orientation({ phi = 80 * H.DEG, theta = -80 * H.DEG, zoom = 0.7, focus = { 2.5, 3, 0 } })

  -- show_sine_wave
  local time = m.ValueTracker(0)
  local graph = m.always_redraw(function()
    return TG.get_time_slice_graph(axes, P.sin_exp, time:get_value(), { stroke_width = 3, span = 2 })
  end)
  local graph_label = m.Tex('\\sin(x)', { color = m.BLUE })
  graph_label:move_to(axes:c2p(PI / 2, 0, 1) + m.OUT * 0.5)
  local first = TG.get_time_slice_graph(axes, P.sin_exp, 0, { stroke_width = 3, span = 2 })
  scene:play(m.Create(first), m.FadeIn(graph_label, { shift = m.IN }))
  scene:remove(first)
  scene:add(graph)
  scene:wait()

  -- show_decay_surface
  local plane = TG.get_const_time_plane(axes, time)
  local slices = m.VGroup()
  for t = 0, 9 do slices:add(TG.get_time_slice_graph(axes, P.sin_exp, t, { stroke_width = 2, span = 2 })) end
  local surface = m.always_redraw(function()
    return TG.get_surface(axes, P.sin_exp, { v_max = time:get_value(), stroke_width = 0 })
  end)
  local exp_pts = {}
  for i = 0, 50 do
    local t = 10 * i / 50
    exp_pts[#exp_pts + 1] = axes:c2p(PI / 2, t, P.sin_exp(PI / 2, t))
  end
  local exp_graph = m.VMobject(exp_pts, { color = m.RED, stroke_width = 3 })
  local exp_label = m.Tex('e^{-\\alpha t}', { color = m.RED }):scale(1.5)
  exp_label:move_to(exp_graph:point_from_proportion(0.3) + m.OUT * 0.8 + m.UP * 0.3)

  scene:move_camera(P.camera())
  scene:add(surface, plane)
  scene:play(m.ChangeValue(time, 10), m.ShowIncreasingSubsets(slices, { int_func = ceil }),
    { run_time = 5, rate_func = m.linear })
  scene:play(m.Create(exp_graph), m.FadeOut(plane), m.FadeIn(exp_label, { shift = m.IN }),
    slices:animate():set_stroke(nil, 1))

  -- linger_at_end
  scene:wait()
  scene:begin_ambient_camera_rotation(-0.02)
  scene:wait(6)
  scene:stop_ambient_camera_rotation()
  H.ctx.sin_exp_end = { mobjects = { input_plane, axes, graph_label, graph, surface, slices, exp_graph, exp_label } }
end

return setmetatable(P, { __call = function(_, scene) return P.run(scene) end })
