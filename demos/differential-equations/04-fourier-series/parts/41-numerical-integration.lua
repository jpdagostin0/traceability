-- NumericalIntegration (_2019/diffyq/part4/staging.py).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- Integrating numerically: chop [0, 1] into pieces of size Delta t and
-- add up f(t) e^{-n 2 pi i t} Delta t.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Integrating numerically', { source = 1278 })
  scene:clear()
  local LP = string.format('#%06X', m.interpolate_color(m.PINK, m.WHITE, 0.25))
  local function c(s) return '{\\textcolor{' .. LP .. '}{' .. s .. '}}' end
  local n = '{\\textcolor{' .. C.YELLOW .. '}{n}}'
  local title = m.TexText('Integrate numerically'):scale(1.5):to_edge(m.UP)
  local line = m.Line(m.LEFT, m.RIGHT):set_width(title:get_width() + 1):next_to(title, m.DOWN)
  scene:add(title, line)
  local integral = m.Tex('c_' .. n .. ' = \\int_0^1 f(' .. c('t') .. ') e^{-' .. n .. ' \\cdot 2\\pi i ' .. c('t') .. '}'
    .. c('dt'), { display = true })
  integral:to_edge(m.LEFT)
  local t = m.ValueTracker(0)
  local sum_tex = m.always_redraw(function()
    local v = string.format('%.2f', t:get_value())
    return m.Tex('\\approx \\text{sum([} \\dots f(' .. c(v) .. ') e^{-' .. n .. ' \\cdot 2\\pi i (' .. c(v) .. ')}('
      .. c('0.01') .. ') \\dots \\text{])}'):next_to(integral, m.DOWN, m.LARGE_BUFF, m.LEFT):shift(m.RIGHT * 1.2)
  end)
  local group = m.VGroup(integral)
  group:next_to(title, m.DOWN, m.LARGE_BUFF)
  integral:to_edge(m.LEFT)
  local delta = m.Tex('\\Delta t', { color = m.PINK }):move_to(integral:get_bottom() + m.vec(4.3, -0.55, 0))
  local input_line = m.UnitInterval({ unit_size = 10 })
  input_line:next_to(integral, m.DOWN, 2.6)
  input_line:set_x(0)
  input_line:add_numbers({ 0, 0.5, 1 }, { font_size = 24 })
  scene:add(integral, sum_tex, delta, input_line)
  local dots = m.always_redraw(function()
    local g = m.VGroup()
    for k = 0, math.floor(t:get_value() * 100 + 0.5) do
      g:add(m.Dot(input_line:n2p(k / 100), { color = m.PINK, radius = 0.03 }):stretch(2, 2))
    end
    return g
  end)
  scene:add(dots)
  scene:play(m.ChangeValue(t, 0.99, { rate_func = function(x) return m.smooth(x) * 0.5 + x * 0.5 end }), { run_time = 15 })
  scene:wait()
end
