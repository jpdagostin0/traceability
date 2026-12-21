-- FourierSeriesFormula (_2019/diffyq/part4/staging.py).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- The formula behind all of it, written out. The video lays it under the
-- inset while the drawing goes on.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('The formula', { source = 102 })
  local formula = m.Tex('c_{\\textcolor{' .. C.YELLOW .. '}{n}} = \\int_0^1 '
    .. 'e^{-2\\pi i {\\textcolor{' .. C.YELLOW .. '}{n}} {\\textcolor{' .. C.PINK .. '}{t}}}'
    .. 'f({\\textcolor{' .. C.PINK .. '}{t}})\\,d{\\textcolor{' .. C.PINK .. '}{t}}')
  formula:set_width(5.8)
  formula:move_to(m.vec(-3.8, -1.8, 0))
  scene:play(m.Write(formula))
  scene:wait()
end
