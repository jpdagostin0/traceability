-- OceanOfPossibilities (_2019/diffyq/part3/temperature_graphs.py): one
-- solution of the heat equation as a surface over (x, t), its time slice
-- sweeping back, the boundary lines x = 0 and x = 2 pi, the initial
-- condition, then the solution drifting through the "ocean" of others.
--
-- Adapted from 3Blue1Brown's "Solving the heat equation | DE3"
-- (github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local H = require 'parts.heat'
local TG = require 'parts.temperature-graph'

local TAU, PI = 2 * math.pi, math.pi
local cos, sin, exp = math.cos, math.sin, math.exp

-- manim picks random signs and rates; these are one such draw.
local SIGNS = { 1, -1, -1, 1, 1, -1, 1, -1, 1, 1, -1, -1, 1, -1, 1, 1, -1, 1, -1 }
local RATES = { 0, 0.2, 0.62, 0.91, 0.55, 0.78, 0.97, 0.66, 0.84, 0.51 }

return function(scene)
  H.begin(scene, 'An ocean of solutions', 57, { three_d = true })
  local k = 0.2
  -- setup_camera
  scene:set_camera_orientation({ phi = 80 * H.DEG, theta = -80 * H.DEG, zoom = 0.8, focus = { 1, 0, 1.2 } })
  scene:begin_ambient_camera_rotation(0.01)
  -- setup_axes
  local cfg = TG.config({ z_min = 0, z_max = 4 })
  local axes = TG.get_three_d_axes(cfg, { include_numbers = true })
  axes:add(axes.input_plane)
  axes:scale(0.8, { about_point = m.ORIGIN })
  axes:center()
  axes:shift(m.OUT + m.RIGHT)
  scene:add(axes)

  -- setup_surface: 2 + sum A_n cos(n x / 2) e^{-k (n/2)^2 t}.
  local initial_As = { 2 }
  for n = 1, 19 do initial_As[n + 1] = 0.8 * SIGNS[n] / n end
  local omegas = {}
  for n = 0, 9 do omegas[n + 1] = n / 2 end
  local ambient = m.ValueTracker(0)
  local function get_A(i)
    local T = ambient:get_value()
    if T <= 0 then return initial_As[i] end
    return 2 * initial_As[i] * sin(RATES[i] * T + PI / 6)
  end
  local function func(x, t)
    local s = 0
    for i, omega in ipairs(omegas) do
      s = s + get_A(i) * cos(omega * x) * exp(-k * omega * omega * t)
    end
    return s
  end
  local surface = m.always_redraw(function() return TG.get_surface(axes, func, { fine = 2 }) end)
  local t_tracker = m.ValueTracker(0)
  local graph = m.always_redraw(function() return TG.get_time_slice_graph(axes, func, t_tracker:get_value()) end)

  -- show_solution
  local opacity = m.ValueTracker(0)
  local plane = m.always_redraw(function()
    local t = t_tracker:get_value()
    return m.Polygon(axes:c2p(0, t, 0), axes:c2p(TAU, t, 0), axes:c2p(TAU, t, 4), axes:c2p(0, t, 4),
      { stroke_width = 0, fill_color = m.WHITE, fill_opacity = opacity:get_value() })
  end)
  scene:add(surface, plane, graph)
  scene:play(m.ChangeValue(opacity, 0.2), m.ChangeValue(t_tracker, 1, { rate_func = m.linear }), { run_time = 1 })
  scene:play(m.ChangeValue(t_tracker, 10, { rate_func = m.linear, run_time = 9 }))
  scene:wait()

  -- reference_boundary_conditions
  local lines, words = m.VGroup(), m.VGroup()
  for _, x in ipairs({ 0, TAU }) do
    local line = m.Line(axes:c2p(x, 0, 0), axes:c2p(x, 10, 0), { stroke_width = 3, color = m.MAROON_B })
    lines:add(line)
    local word = m.TexText('Boundary', { color = m.MAROON_B })
    word:scale(1.2)
    word:move_to(line:get_center() + m.OUT * 0.4)
    words:add(word)
  end
  local boundary_curves = m.always_redraw(function()
    local g = m.VGroup()
    for _, x in ipairs({ 0, TAU }) do
      local pts = {}
      for i = 0, 40 do
        local t = 10 * i / 40
        pts[#pts + 1] = axes:c2p(x, t, func(x, t))
      end
      g:add(m.VMobject(pts, { color = m.MAROON_B, stroke_width = 3 }))
    end
    return g
  end)
  scene:stop_ambient_camera_rotation()
  scene:move_camera({ theta = -45 * H.DEG, run_time = 1.5, added_anims = {
    m.LaggedStartMap(m.Create, lines), m.LaggedStartMap(m.FadeIn, words), m.FadeOut(axes.y_axis.numbers),
  } })
  scene:play(m.TransformFromCopy(lines, boundary_curves:copy()))
  scene:add(boundary_curves)
  scene:wait()
  scene:move_camera({ theta = -70 * H.DEG, run_time = 1.5 })

  -- reference_initial_condition
  scene:play(m.ChangeValue(t_tracker, 0, { run_time = 2 }))
  scene:play(m.FadeOut(plane))

  -- ambiently_change_solution
  scene:begin_ambient_camera_rotation(0.01)
  scene:play(m.ChangeValue(ambient, 11, { rate_func = m.linear }), { run_time = 11 })
  scene:stop_ambient_camera_rotation()
end
