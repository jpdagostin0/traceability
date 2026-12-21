-- SlopeOfCircleExample: the circle x^2 + y^2 = 5^2, the slope of its
-- tangent at (3, 4), a tiny step dx, dy seen through a zoomed canvas, and
-- the implicit derivative 2x dx + 2y dy = 0 giving dy/dx = -x/y.
--
-- Adapted from 3Blue1Brown's "Implicit differentiation, what's going on
-- here?" (_2017/eoc/chapter6.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.circle'

return function(scene)
  scene:section('A circle of radius 5', { source = 16.8 })
  scene:clear()
  -- The video pauses before the dot and holds the coloured equation.
  local s = C.new({ hold = { 0.5, 3.5 } })
  C.setup_plane(scene, s)
  C.introduce_circle(scene, s)
  C.talk_through_pythagorean_theorem(scene, s)

  scene:section('The slope of a tangent line', { source = 40.5 })
  C.draw_example_slope(scene, s)
  scene:section('Perpendicular to the radius', { source = 48.1 })
  C.show_perpendicular_radius(scene, s)

  scene:section('Zoom in on a tiny step', { source = 63.6 })
  C.show_dx_and_dy(scene, s)
  C.write_slope_as_dy_dx(scene, s)

  scene:section('Not the graph of a function', { source = 88.5 })
  C.point_out_this_is_not_a_graph(scene, s)

  scene:section('Differentiate both sides', { source = 124.9 })
  C.perform_implicit_derivative(scene, s)

  scene:section('The slope at (3, 4)', { source = 176.0 })
  C.show_final_slope(scene, s)
end
