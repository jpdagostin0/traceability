-- DefineDualTransform (add_title, show_triple_cross_product): what a
-- student might think the 3D cross product is: u x v x w as det[u v w].
--
-- Adapted from 3Blue1Brown's "Cross products in the light of linear
-- transformations" (_2016/eola/chapter8p2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local Dual = require 'parts.dual'

return function(scene)
  scene:section('What a student might think', { source = 259 })
  scene:clear()
  Dual.add_title(scene)
  scene:wait(5)
  scene:section('Three vectors', { source = 265 })
  Dual.show_triple_cross_product(scene)
end
