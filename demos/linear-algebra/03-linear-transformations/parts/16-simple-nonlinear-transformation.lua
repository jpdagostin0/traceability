-- SimpleNonlinearTransformationScene: grid lines get curved.
--
-- Adapted from 3Blue1Brown's "Linear transformations and matrices"
-- (_2016/eola/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local N = require 'parts.nonlinear'

return function(scene)
  scene:section('Not linear: lines curve', { source = 170 })
  scene:clear()
  N.play(scene, N.curvy_squish, 'Not linear: some lines get curved')
end
