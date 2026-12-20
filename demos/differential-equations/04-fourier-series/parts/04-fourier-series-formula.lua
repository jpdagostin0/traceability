-- FourierSeriesFormula (_2019/diffyq/part4/staging.py).
--
-- Adapted from 3Blue1Brown's "But what is a Fourier series?" (DE4,
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
--
-- The formula behind all of it, written out.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('The formula', { source = 102 })
  scene:clear()
  local formula = m.Tex('{\\textcolor{' .. C.GREEN .. '}{c}}_{\\textcolor{' .. C.YELLOW .. '}{n}} = \\int_0^1 '
    .. 'e^{-2\\pi i {\\textcolor{' .. C.YELLOW .. '}{n}} {\\textcolor{' .. C.PINK .. '}{t}}}'
    .. 'f({\\textcolor{' .. C.PINK .. '}{t}})\\,d{\\textcolor{' .. C.PINK .. '}{t}}', { display = true })
  formula:scale(1.4)
  scene:play(m.Write(formula))
  scene:wait()
end
