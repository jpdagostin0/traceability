-- TranslationOfInformation, continued after ThisIsAStandardFormula: each
-- term of the general polynomial in turn, and the polynomial around a
-- moving point a.
--
-- Adapted from 3Blue1Brown's "Taylor series" (_2017/eoc/chapter10.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local T = require 'parts.translation'

return function(scene)
  scene:section('One term at a time', { source = 752 })
  scene:clear()
  local p = T.last
  scene:add(p.axes, p.x_axis_labels, p.graph, p.v_line, p.dot, p.derivs_at_zero, p.polynomial)
  T.walk_through_terms(scene, p)
  scene:section('Around any input a', { source = 782 })
  T.show_polynomial_around_a(scene, p)
end
