-- IntegrateConstant: integrating f(t) = 1 from 0 to ever larger T, the area
-- (and the integral) grows without bound.
--
-- Adapted from 3Blue1Brown's "But what is a Laplace Transform?" (_2025/laplace/integration.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local L = require 'parts.laplace'

return function(scene)
  scene:section('Integrating a constant blows up', { source = 636 })
  scene:clear()
  L.flat(scene)
  local axes = m.Axes({ x_range = { 0, 100, 5 }, y_range = { 0, 2, 0.25 }, x_length = 100, y_length = 3,
    axis_config = { include_tip = false, stroke_width = 2 } })
  axes:shift(m.vec(-6.4, -3.3, 0) - axes:c2p(0, 0))
  local graph = axes:plot(function() return 1 end, { color = m.BLUE, stroke_width = 3, samples = 10 })
  local label = m.Tex('f(t) = 1'):next_to(axes:c2p(9, 1), m.UP)
  local T = m.ValueTracker(0.01)
  local rect = m.always_redraw(function()
    local t = T:get_value()
    return m.Polygon(axes:c2p(0, 0), axes:c2p(t, 0), axes:c2p(t, 1), axes:c2p(0, 1),
      { fill_color = m.BLUE, fill_opacity = 0.5, stroke_color = m.WHITE, stroke_width = 2 })
  end)
  local integral = m.always_redraw(function()
    local t = T:get_value()
    local s = string.format(t < 10 and '%.1f' or '%.0f', t)
    return m.Tex('\\int_0^{' .. s .. '} 1 \\, dt = ' .. s, { font_size = 60, display = true }):move_to(m.vec(0, 1.5, 0))
      :fix_in_frame()
  end)
  scene:add(axes, graph, label, rect, integral)
  L.reorient(scene, 0, 0, { 30, 10, 0 }, 40, 7, { m.ChangeValue(T, 70, { rate_func = m.rush_into }) })
end
