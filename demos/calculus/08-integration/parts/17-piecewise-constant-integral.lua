-- PiecewiseConstantPlot, fourth stretch: the velocity at the start of the
-- interval, 7 m/s times 0.25 s as the rectangle's area, v(t) dt for every
-- rectangle, the integral sign as a sum from 0 to 8, the two roles of dt,
-- and the area under the curve that the sums approach.
--
-- Adapted from 3Blue1Brown's "Integration and the fundamental theorem of
-- calculus" (_2017/eoc/chapter8.py of github.com/3b1b/videos). CC BY-NC-SA
-- 4.0, see demos/LICENSE.
local m = require 'manim'
local P = require 'parts.piecewise'

return function(scene)
  scene:section('The height at the left side', { source = 342 })
  P.resume(scene)
  P.show_specific_rectangle_3(scene)
  scene:section('v(t) dt for every rectangle', { source = 374 })
  P.show_v_dt_for_all_rectangles(scene)
  scene:section('The integral sign', { source = 389 })
  P.write_integral_symbol(scene)
  scene:section('Two roles of dt', { source = 415 })
  P.roles_of_dt(scene)
  scene:section('What the sum approaches', { source = 442 })
  P.what_does_sum_approach(scene)
  P.pause(scene)
end
