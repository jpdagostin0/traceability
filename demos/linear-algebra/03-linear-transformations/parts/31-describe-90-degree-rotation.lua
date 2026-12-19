-- Describe90DegreeRotation: a quarter turn counterclockwise has columns
-- (0, 1) and (-1, 0).
--
-- Adapted from 3Blue1Brown's "Linear transformations and matrices"
-- (_2016/eola/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local describe = require 'parts.describe'

return function(scene)
  scene:section('A 90 degree rotation', { source = 480 })
  scene:clear()
  describe(scene, { { 0, 1 }, { -1, 0 } }, '$90^\\circ$ rotation counterclockwise', { 488, 493, 502 })
end
