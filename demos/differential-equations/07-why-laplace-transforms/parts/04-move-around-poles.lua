-- MoveAroundPolesSeeDynamics (derivatives.py), first half: a function f(t)
-- built from five exponential pieces drives a mass along a number line and
-- is graphed over time; its transform F(s) rises over the s-plane as a
-- surface with a pole above each piece's s, seen from the side, then from
-- above.
--
-- Adapted from 3Blue1Brown's "Why Laplace transforms are so useful"
-- (_2025/laplace/derivatives.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local G = require 'parts.complex_graph'

local P = {}
C.poles = P

-- One clock for the whole class (t_tracker increments with dt).
function P.tick(scene, dur, ...)
  local anims = { ... }
  P.t = P.t + dur
  anims[#anims + 1] = m.ChangeValue(P.clock, P.t, { rate_func = m.linear, run_time = dur })
  anims[#anims + 1] = { run_time = dur }
  scene:play(unpack(anims))
end

function P.time_func(amp)
  return function(t)
    local sum = 0
    for _, s in ipairs(P.s_values) do sum = sum + G.exp({ s[1] * t, s[2] * t })[1] end
    return amp * sum
  end
end

function P.s_func(amp)
  return function(z)
    local sum = { 0, 0 }
    for _, s in ipairs(P.s_values) do
      sum = G.add(sum, G.div({ 1, 0 }, { z[1] - s[1] + 1e-5, z[2] - s[2] }))
    end
    return { amp * sum[1], amp * sum[2] }
  end
end

function P.graph()
  return G.complex_graph(P.s_plane, P.s_func(0.5), { resolution = 61, mesh_resolution = 31, cap = 5 })
end

return function(scene)
  C.start(scene, 'Poles of a transform', 127)
  P.t = 0
  P.clock = m.ValueTracker(0)
  P.s_values = { { 0, 2 }, { 0, -2 }, { -0.2, 1 }, { -0.2, -1 }, { -1, 0 } }

  local s_plane = G.s_plane({ x_range = { -3, 3 }, y_range = { -3, 3 }, unit = 1, font_size = 20 })
  P.s_plane = s_plane
  local s_points = m.always_redraw(function()
    local g = m.VGroup()
    for _, s in ipairs(P.get_s_values and P.get_s_values() or P.s_values) do g:add(G.glow_dot(s_plane.n2p(s))) end
    return g
  end)

  -- frame.reorient(-14, 82, 0, (-4.89, 2.68, 3.02), 10.32)
  scene:set_camera_orientation({ phi = 82 * m.DEGREES, theta = -104 * m.DEGREES, zoom = 8 / 10.32,
    focus = { -4.89, 2.68, 3.02 } })

  -- Title
  local arrow = m.Vector(m.RIGHT * 3, { stroke_width = 6 })
  local title = m.VGroup(C.tex('f(@t)', { font_size = 72 }), arrow, C.tex('F(@s)', { font_size = 72 }))
  title:arrange(m.RIGHT, 0.25):to_edge(m.UP)
  local lt_label = m.Tex('\\mathcal{L}'):next_to(arrow, m.UP, 0)
  title:fix_in_frame()
  lt_label:fix_in_frame()
  scene:add(title[1])

  -- Time graph
  local axes = m.Axes({ x_range = { 0, 15, 1 }, y_range = { -2, 2, 1 }, x_length = 6, y_length = 3,
    axis_config = { include_tip = false, stroke_width = 2 } })
  axes:to_edge(m.LEFT):shift(m.DOWN * 2)
  axes:fix_in_frame()
  P.amp = function() return 1 end
  P.func = P.time_func(0.4)
  local time_graph = m.always_redraw(function()
    local f = P.graph_func or P.func
    -- set_clip_plane: the graph stays inside the axes.
    local function clipped(t) return math.max(-2, math.min(2, f(t))) end
    return axes:plot(clipped, { x_range = { 0, 15 }, samples = 300, color = m.BLUE, stroke_width = 2 })
      :fix_in_frame()
  end)
  scene:add(axes, time_graph)

  -- Mass on a number line above the graph
  local number_line = m.NumberLine({ x_range = { -2, 2, 1 }, length = 6, include_numbers = true })
  number_line:next_to(axes, m.UP, 1.0)
  number_line:fix_in_frame()
  local function mass_x() return P.func(P.clock:get_value()) end
  local mass = m.always_redraw(function()
    local x = math.max(-2.2, math.min(2.2, mass_x()))
    local tip_point = number_line:number_to_point(x)
    local tip = m.Triangle():scale(0.12):stretch(0.6, 1):rotate(math.pi)
    tip:set_fill(m.WHITE, 1):set_stroke(nil, 0):next_to(tip_point, m.UP, 0)
    local block = m.Square({ side_length = 0.5, fill_color = m.BLUE_E, fill_opacity = 1, stroke_color = m.WHITE,
      stroke_width = 2 }):next_to(tip, m.UP, 0.1)
    local g = m.VGroup(tip, block)
    -- v_vect: five times the velocity, clipped to one unit.
    local dt = 1 / 30
    local v = (P.func(P.clock:get_value()) - P.func(math.max(0, P.clock:get_value() - dt))) / dt
    local len = math.max(-1, math.min(1, 5 * v * dt * number_line:get_unit_size()))
    if math.abs(len) > 0.03 then
      local c = block:get_center()
      g:add(m.Arrow(c, { c[1] + len, c[2], 0 }, { buff = 0, color = m.RED, stroke_width = 4, tip_length = 0.12 }))
    end
    return g:fix_in_frame()
  end)
  scene:add(number_line, mass)
  P.tick(scene, 5)

  -- Show graph
  local graph = P.graph()
  P.graph_mob = graph
  scene:add(s_plane)
  P.tick(scene, 1,
    m.FadeIn(s_plane, { lag_ratio = 0.01 }),
    m.FadeIn(s_points),
    m.FadeIn(graph),
    m.Write(m.VGroup(arrow, lt_label)),
    m.FadeIn(title[3], { shift = m.RIGHT }))
  -- frame.reorient(0, 0, 0, (-5.0, 1.08, 0.0), 9.62).set_field_of_view(10 * DEG)
  scene:stop_ambient_camera_rotation()
  P.t = P.t + 3
  scene:move_camera({ phi = 0, theta = -90 * m.DEGREES, zoom = 8 / 9.62, focus = { -5, 1.08, 0 }, run_time = 3,
    added_anims = { m.ChangeValue(P.clock, P.t, { rate_func = m.linear, run_time = 3 }) } })
  P.tick(scene, 8)
  P.tick(scene, 10)
  P.s_points = s_points
  C.save('poles', scene)
end
