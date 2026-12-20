-- SimpleComplexExponentExample (_2019/diffyq/part4/complex_functions.py).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- e^{it} walks around the unit circle as t ticks forward, one radian per
-- second, its value read off beside it.
local m = require 'manim'
local IO = require 'parts.io'
local cos, sin = math.cos, math.sin

return function(scene)
  scene:section('e to the i t', { source = 778 })
  scene:clear()
  -- setup_plane: a plane scaled by 2, shifted down.
  local plane = m.ComplexPlane({ x_range = { -4, 4, 1 }, y_range = { -3, 3, 1 }, x_length = 16, y_length = 12,
    background_line_style = { stroke_color = m.BLUE_D, stroke_width = 2 } })
  plane:shift(m.DOWN)
  plane:add_coordinates(nil, nil, { font_size = 22 })
  scene:add(plane)
  local rect, line = IO.input_space({ width = 14, height = 1.5, x_max = 25, step = 1, margin = 1.5, line_shift = 0,
    numbers = { 0, 5, 10, 15, 20, 25 } })
  scene:add(rect, line)
  local input = m.ValueTracker(0)
  local tip, label = IO.input_tip(line, input)
  scene:add(tip, label)
  -- setup_output_trackers
  local function out_point() return plane:n2p(cos(input:get_value()), sin(input:get_value())) end
  local path = m.always_redraw(function()
    local t = input:get_value()
    local n = math.max(2, math.floor(t * 10))
    local pts = {}
    for i = 0, n do
      local s = t * i / n
      pts[#pts + 1] = plane:n2p(cos(s), sin(s))
    end
    return m.VMobject(pts, { color = m.YELLOW, stroke_width = 2 })
  end)
  local vector = m.always_redraw(function()
    return m.Arrow(plane:n2p(0), out_point(), { buff = 0, opacity = 0.75 })
  end)
  local out_label = m.always_redraw(function()
    local t = input:get_value()
    local p = out_point() + m.vec(0.55 * cos(t), 0.55 * sin(t), 0)
    return m.Tex('e^{i{\\textcolor{' .. IO.PINK .. '}{t}}}'):scale(1.2):add_background_rectangle():move_to(p)
  end)
  local static_label = m.Tex('e^{i{\\textcolor{' .. IO.PINK .. '}{t}}} \\approx')
  static_label:next_to(plane:c2p(1, 1), m.UR)
  local decimal = m.always_redraw(function()
    local t = input:get_value()
    local s = string.format('%+.2f %s %.2fi', cos(t), sin(t) < 0 and '-' or '+', math.abs(sin(t)))
    return m.Tex(s):scale(0.8):add_background_rectangle():next_to(static_label, m.RIGHT, 2 * m.SMALL_BUFF)
  end)
  scene:add(path, vector, out_label, static_label, decimal)
  scene:play(m.ChangeValue(input, 25, { rate_func = m.linear }), { run_time = 25 })
  scene:section('More than shorthand', { source = 807 })
  scene:wait(20)
end
