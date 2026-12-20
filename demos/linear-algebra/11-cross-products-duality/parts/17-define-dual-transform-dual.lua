-- DefineDualTransform (introduce_dual_vector, expand_dot_product,
-- ask_question): the function is linear, so it is a dot product with a
-- vector p; written out, p's coordinates are the coefficients of x, y, z
-- in the determinant.
--
-- Adapted from 3Blue1Brown's "Cross products in the light of linear
-- transformations" (_2016/eola/chapter8p2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local Dual = require 'parts.dual'

return function(scene)
  scene:section('This function is linear', { source = 375 })
  Dual.introduce_dual_vector(scene)
  scene:section('What this means computationally', { source = 449 })
  Dual.expand_dot_product(scene)
  scene:section('What vector p?', { source = 531 })
  Dual.ask_question(scene)
end
