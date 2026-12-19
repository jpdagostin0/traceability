-- OrientationReversing3DTransformation: a 3D transformation that reverses orientation (an empty class in the source; a projected 3D view).
--
-- Adapted from 3Blue1Brown's "The determinant" (_2016/eola/chapter5.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local Cube = require 'parts.cube'

return function(scene)
  scene:section('Orientation reversed in 3D', { source = 435 })
  local view = Cube.new(scene, { shown = 1 })
  view:transform({ { 0, 1, 0 }, { 1, 0, 0 }, { 0.3, 0.3, 1 } }, 3)
  view:turn(2)
end
