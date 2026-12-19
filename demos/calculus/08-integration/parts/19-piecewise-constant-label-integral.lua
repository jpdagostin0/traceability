-- PiecewiseConstantPlot, last stretch: the expression is called the
-- integral of v(t).
--
-- Adapted from 3Blue1Brown's "Integration and the fundamental theorem of
-- calculus" (_2017/eoc/chapter8.py of github.com/3b1b/videos). CC BY-NC-SA
-- 4.0, see demos/LICENSE.
local m = require 'manim'
local P = require 'parts.piecewise'

return function(scene)
  scene:section('A huge number of tiny things', { source = 488 })
  P.resume(scene)
  scene:play(unpack(P.wave_rects(P.state.rects, 3)))
  scene:section('The integral of v(t)', { source = 502 })
  P.label_integral(scene)
end
