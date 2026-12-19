-- PiecewiseConstantPlot, third stretch: the constant may be any value
-- between 7 and 8.4; it does not matter as dt shrinks.
--
-- Adapted from 3Blue1Brown's "Integration and the fundamental theorem of
-- calculus" (_2017/eoc/chapter8.py of github.com/3b1b/videos). CC BY-NC-SA
-- 4.0, see demos/LICENSE.
local m = require 'manim'
local P = require 'parts.piecewise'

return function(scene)
  scene:section('Any height between 7 and 8.4', { source = 313 })
  P.resume(scene)
  P.show_specific_rectangle_2(scene)
  P.pause(scene)
end
