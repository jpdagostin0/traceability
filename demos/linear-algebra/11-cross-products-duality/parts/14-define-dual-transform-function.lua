-- DefineDualTransform (write_function): not the real cross product;
-- with u a variable (x, y, z) the determinant is a function f of it.
--
-- Adapted from 3Blue1Brown's "Cross products in the light of linear
-- transformations" (_2016/eola/chapter8p2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local Dual = require 'parts.dual'

return function(scene)
  scene:section('Not the real cross product', { source = 293 })
  Dual.not_real(scene)
  scene:wait(4)
  Dual.write_function(scene)
end
