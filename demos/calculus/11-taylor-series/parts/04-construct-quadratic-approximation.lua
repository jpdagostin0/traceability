-- ConstructQuadraticApproximation: c0 + c1 x + c2 x^2 fitted to cos(x)
-- at 0, one constant per matched derivative, ending at 1 - x^2/2.
--
-- Adapted from 3Blue1Brown's "Taylor series" (_2017/eoc/chapter10.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local Q = require 'parts.quadratic'

return function(scene)
  scene:section('A quadratic near x = 0', { source = 120 })
  scene:clear()
  local p = Q.new()
  Q.setup_axes(scene, p)
  Q.add_cosine_graph(scene, p)
  Q.add_quadratic_graph(scene, p)
  scene:section('Three free constants', { source = 131 })
  Q.introduce_quadratic_constants(scene, p)
  scene:section('Matching the value at 0', { source = 153 })
  Q.show_value_at_zero(scene, p)
  scene:section('c0 = 1', { source = 165 })
  Q.set_c0_to_one(scene, p)
  scene:section('c1 and c2 still free', { source = 173 })
  Q.let_c1_and_c2_vary(scene, p)
  scene:section('Matching the tangent slope', { source = 185 })
  Q.show_tangent_slope(scene, p)
  scene:section('The derivative of cosine', { source = 198 })
  Q.compute_cosine_derivative(scene, p)
  scene:section('The derivative of the quadratic', { source = 207 })
  Q.compute_polynomial_derivative(scene, p)
  scene:section('c2 still free', { source = 233 })
  Q.let_c2_vary(scene, p)
  scene:section('Cosine curves downward', { source = 244 })
  Q.point_out_negative_concavity(scene, p)
  scene:section('The second derivative of cosine', { source = 261 })
  Q.compute_cosine_second_derivative(scene, p)
  scene:section('Matching curvature', { source = 272 })
  Q.show_matching_curvature(scene, p)
  Q.show_matching_tangent_lines(scene, p)
  scene:section('The second derivative of the quadratic', { source = 294 })
  Q.compute_polynomial_second_derivative(scene, p)
  scene:section('1 - x squared over 2', { source = 316 })
  Q.box_final_answer(scene, p)
end
