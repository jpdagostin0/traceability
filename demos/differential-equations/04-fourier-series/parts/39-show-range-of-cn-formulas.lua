-- ShowRangeOfCnFormulas (_2019/diffyq/part4/staging.py).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- The same integral for every n from -50 to 50.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('One integral per n', { source = 1236 })
  scene:clear()
  local LP = string.format('#%06X', m.interpolate_color(m.PINK, m.WHITE, 0.25))
  local formulas = m.VGroup()
  for _, n in ipairs({ -50, false, -1, 0, 1, false, 50 }) do
    if n == false then
      formulas:add(m.Tex('\\vdots'))
    else
      formulas:add(m.Tex('c_{\\textcolor{' .. C.YELLOW .. '}{' .. n .. '}} = \\int_0^1 f({\\textcolor{' .. LP .. '}{t}})'
        .. 'e^{{\\textcolor{' .. C.YELLOW .. '}{' .. (-n) .. '}} \\cdot 2\\pi i {\\textcolor{' .. LP .. '}{t}}}'
        .. '{\\textcolor{' .. LP .. '}{dt}}', { display = true }))
    end
  end
  formulas:scale(0.7)
  formulas:arrange(m.DOWN, m.MED_LARGE_BUFF, { aligned_edge = m.LEFT })
  formulas[2]:shift(m.RIGHT * m.MED_LARGE_BUFF)
  formulas[6]:shift(m.RIGHT * m.MED_LARGE_BUFF)
  formulas:set_height(m.FRAME_HEIGHT - 0.5)
  formulas:to_edge(m.LEFT)
  scene:play(m.LaggedStartMap(m.FadeIn, formulas, { lag_ratio = 0.2, run_time = 4 }))
  scene:wait()
end
