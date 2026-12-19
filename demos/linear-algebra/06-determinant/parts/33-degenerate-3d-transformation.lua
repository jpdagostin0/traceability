-- Degenerate3DTransformation: space squished flat: determinant 0 (an empty class in the source; a projected 3D view).
--
-- Adapted from 3Blue1Brown's "The determinant" (_2016/eola/chapter5.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local Cube = require 'parts.cube'

return function(scene)
  scene:section('Squished flat', { source = 392 })
  local view = Cube.new(scene, { shown = 1 })
  view:turn(1)
  view:transform({ { 1, 0, 1 }, { 0.5, 1, 1.5 }, { 1, 0, 1 } }, 4)
  view:turn(5)
end
