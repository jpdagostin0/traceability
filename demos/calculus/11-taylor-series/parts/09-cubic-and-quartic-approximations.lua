-- CubicAndQuarticApproximations: a cubic term adds nothing (c3 = 0), a
-- quartic term with c4 = 1/24 hugs cos(x) further out.
--
-- Adapted from 3Blue1Brown's "Taylor series" (_2017/eoc/chapter10.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.cubic'

return function(scene)
  scene:section('A cubic term', { source = 390 })
  scene:clear()
  local p = C.new()
  C.add_background(scene, p)
  C.take_third_derivative_of_cubic(scene, p)
  scene:section('The third derivative of cosine', { source = 416 })
  C.show_third_derivative_of_cosine(scene, p)
  scene:section('c3 = 0', { source = 423 })
  C.set_c3_to_zero(scene, p)
  scene:section('No cubic does better', { source = 429 })
  C.show_cubic_curves(scene, p)
  scene:section('A quartic term', { source = 441 })
  C.add_quartic_term(scene, p)
  scene:section('The fourth derivative of cosine', { source = 447 })
  C.show_fourth_derivative_of_cosine(scene, p)
  scene:section('The fourth derivative of the quartic', { source = 454 })
  C.take_fourth_derivative_of_quartic(scene, p)
  scene:section('c4 = 1/24', { source = 471 })
  C.solve_for_c4(scene, p)
  scene:section('1 - x squared over 2 + x to the fourth over 24', { source = 479 })
  C.show_quartic_approximation(scene, p)
end
