-- AnalyzeSineCurve (_2019/diffyq/part3/temperature_graphs.py) shared by
-- its two parts (the video cuts away to SineCurveIsUnrealistic between
-- show_sine_wave_on_axes and reference_curvature): the axes, the sine
-- graph with an amplitude tracker, and the v-line / curve-segment / little
-- vector helpers.
--
-- Adapted from 3Blue1Brown's "Solving the heat equation | DE3"
-- (github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local H = require 'parts.heat'
local TG = require 'parts.temperature-graph'

local TAU = 2 * math.pi
local sin, max, min = math.sin, math.max, math.min

local A = {}

A.ORIGIN_POINT = m.LEFT * 3
-- tex_to_color_map: {x} green, T yellow, {t} pink.
A.T = '\\textcolor{#FFFF00}{T}'

--- Colours a label as the class does ({x} green, T yellow).
function A.tex(...)
  local args = { ... }
  for i, a in ipairs(args) do
    if type(a) == 'string' then
      a = a:gsub('{x}', '{\\textcolor{' .. H.X_HEX .. '}{x}}')
      a = a:gsub('{t}', '{\\textcolor{#D147BD}{t}}')
      a = a:gsub('{T}', '{' .. A.T .. '}')
      args[i] = a
    end
  end
  return m.Tex(unpack(args))
end

--- setup_axes: the temperature axes seen side on (time points into the
--- screen and is hidden), origin at ORIGIN_POINT.
function A.setup_axes()
  local cfg = TG.config({ z_min = -1.5, z_max = 1.5, z_unit = 2, z_tick = 0.5 })
  local axes = TG.get_three_d_axes(cfg, { include_labels = false })
  axes:remove(axes.y_axis)
  axes:rotate(90 * m.DEGREES, { axis = m.LEFT, about_point = axes:c2p(0, 0, 0) })
  axes:shift(A.ORIGIN_POINT - axes:c2p(0, 0, 0))
  local c2p = TG.affine(axes)
  local x_label = m.Tex('x', { font_size = 40 }):next_to(c2p(TAU, 0, 0), m.RIGHT)
  local z_label = m.TexText('Temperature', { font_size = 36 }):next_to(c2p(0, 0, 1.5), m.UP, m.SMALL_BUFF)
  local numbers = m.VGroup()
  for _, tv in ipairs({ { '\\frac{\\pi}{2}', TAU / 4 }, { '\\pi', TAU / 2 }, { '\\frac{3\\pi}{2}', 3 * TAU / 4 },
    { '2\\pi', TAU } }) do
    numbers:add(m.Tex(tv[1], { font_size = 26 }):next_to(c2p(tv[2], 0, 0), m.DOWN))
  end
  for z = -1, 1 do
    numbers:add(m.Tex(tostring(z), { font_size = 30 }):next_to(c2p(0, 0, z), m.LEFT))
  end
  axes.x_axis.label, axes.z_axis.label = x_label, z_label
  -- The temperature label stays out of the group: the equation laid over
  -- the scene later takes its place.
  axes:add(x_label, numbers)
  A.z_label = z_label
  A.axes, A.c2p = axes, c2p
  A.amp = m.ValueTracker(1)
  return axes
end

function A.point(x, z) return A.c2p(x, 0, z) end

--- The sine graph at amplitude `a`.
function A.graph_at(a, opts)
  opts = opts or {}
  return TG.get_time_slice_graph(A.axes, function(x) return a * sin(x) end, 0,
    { stroke_width = opts.stroke_width or 4, span = 2, color = opts.color })
end

--- get_v_line_with_x_tracker: a dashed line from the axis up to `f(x)`.
function A.v_line(x_tracker, f, make)
  return m.always_redraw(function()
    local x = x_tracker:get_value()
    if make then return make(A.point(x, 0), A.point(x, f(x))) end
    return m.DashedLine(A.point(x, 0), A.point(x, f(x)))
  end)
end

--- get_curve_segment_with_x_tracker: the stretch of the graph within
--- delta_x (0.5) of the tracker, white and thick.
function A.curve_segment(x_tracker, delta_x)
  delta_x = delta_x or 0.5
  return m.always_redraw(function()
    local x = x_tracker:get_value()
    local a = A.amp:get_value()
    local x0, x1 = max(0, x - delta_x), min(TAU, x + delta_x)
    if x1 - x0 < 1e-3 then return m.VGroup() end
    local pts = {}
    for i = 0, 20 do
      local u = x0 + (x1 - x0) * i / 20
      pts[#pts + 1] = A.point(u, a * sin(u))
    end
    return m.VMobject(pts, { color = m.WHITE, stroke_width = 5 })
  end)
end

--- get_lil_vector: from the graph halfway to the axis, red.
function A.lil_vector(x, a)
  local p = A.point(x, a * sin(x))
  local q = A.point(x, 0)
  return m.Arrow(p, p + (q - p) * 0.5, { buff = 0, color = m.RED, stroke_width = 4,
    max_tip_length_to_length_ratio = 0.5, tip_length = 0.2 })
end

function A.many_lil_vectors(a, n)
  n = n or 13
  local g = m.VGroup()
  for i = 0, n - 1 do g:add(A.lil_vector(TAU * i / (n - 1), a)) end
  return g
end

return A
