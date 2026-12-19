-- Transforming3DCube: the unit cube on i-hat, j-hat and k-hat becomes a slanted parallelepiped (an empty class in the source; drawn as a projected 3D view).
--
-- Adapted from 3Blue1Brown's "The determinant" (_2016/eola/chapter5.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local Cube = require 'parts.cube'

return function(scene)
  scene:section('The unit cube', { source = 336 })
  local view = Cube.new(scene)
  view:turn(4)
  view:show_cube(2)
  view:turn(10)
  scene:section('Warped into a slanty cube', { source = 364 })
  view:transform({ { 1, 0, 0.5 }, { 0.5, 1, 0 }, { 1, 0, 1 } }, 3)
  view:turn(3)
end
