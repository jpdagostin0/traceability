-- IntroduceUnitCircleWithSine: walk 0.8 along the unit circle, sin(theta)
-- is the height of where you stand, and it bobs between -1 and 1 as you
-- keep walking. A GraphScene.
--
-- Adapted from 3Blue1Brown's "Derivative formulas through geometry"
-- (_2017/eoc/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local U = require 'parts.unit-circle'

return function(scene)
  scene:section('Walking theta along the circle', { source = 775 })
  scene:clear()
  local u = U.new()
  U.setup_axes(scene, u)
  U.add_title(scene, u)
  U.introduce_unit_circle(scene, u)
  U.draw_example_radians(scene, u)
  scene:section('Sine is the height', { source = 791 })
  U.label_sine(scene, u)
  U.walk_around_circle(scene, u)
end
