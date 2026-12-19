-- PiecewiseConstantPlot, second stretch: distance on each interval as a
-- rectangle, thinner rectangles following the curve, dt = 0.25, and the
-- interval from t = 1 to 1.25 where the velocity goes from 7 to 8.4.
--
-- Adapted from 3Blue1Brown's "Integration and the fundamental theorem of
-- calculus" (_2017/eoc/chapter8.py of github.com/3b1b/videos). CC BY-NC-SA
-- 4.0, see demos/LICENSE.
local m = require 'manim'
local P = require 'parts.piecewise'

return function(scene)
  scene:section('Distance on each interval', { source = 237 })
  P.resume(scene)
  P.compute_distance_on_each_interval(scene)
  scene:section('Approximating the curve', { source = 249 })
  P.approximate_original_curve(scene)
  scene:section('dt = 0.25', { source = 264 })
  P.revert_to_specific_approximation(scene)
  scene:section('From t = 1 to 1.25', { source = 278 })
  P.show_specific_rectangle_1(scene)
  P.pause(scene)
end
