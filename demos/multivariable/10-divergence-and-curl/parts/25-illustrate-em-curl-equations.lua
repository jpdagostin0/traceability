-- IllustrateEMCurlEquations: a changing electric field makes a magnetic
-- one and back, the waves that are light.
--
-- Change: the original is an externally animated clip (no manim source);
-- this stand-in draws a travelling wave of electric (blue) and magnetic
-- (yellow) field vectors at right angles, seen at a slant.
--
-- Adapted from 3Blue1Brown's "Divergence and curl" (_2018/div_curl.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local D = require 'parts.div_curl'

return function(scene)
  scene:section('Light waves', { source = 446 })
  scene:clear()
  local time = m.ValueTracker(0)
  local slant = m.vec(0.45, -0.3, 0)
  local axis = m.Line(m.LEFT * 6.5, m.RIGHT * 6.5, { color = m.GREY, stroke_width = 2 })
  local wave = m.always_redraw(function()
    local t = time:get_value()
    local g = m.VGroup()
    for x = -6, 6, 0.25 do
      local a = math.sin(1.2 * x - 3 * t)
      if math.abs(a) > 0.03 then
        local p = m.vec(x, 0, 0)
        g:add(m.Arrow(p, p + m.UP * (2 * a), { buff = 0, color = m.BLUE, stroke_width = 3, tip_length = 0.12 }))
        g:add(m.Arrow(p, p + slant * (3 * a), { buff = 0, color = m.YELLOW, stroke_width = 3, tip_length = 0.12 }))
      end
    end
    return g
  end)
  local labels = m.VGroup(m.Tex('\\textbf{E}'):set_color(m.BLUE), m.Tex('\\textbf{B}'):set_color(m.YELLOW))
  labels[1]:move_to(m.vec(-6, 2.6, 0))
  labels[2]:move_to(m.vec(-4.2, -1.3, 0))
  scene:add(axis, wave)
  scene:play(m.FadeIn(labels), m.ChangeValue(time, 1, { run_time = 1, rate_func = m.linear }))
  scene:play(m.ChangeValue(time, 9, { run_time = 8, rate_func = m.linear }))
end
