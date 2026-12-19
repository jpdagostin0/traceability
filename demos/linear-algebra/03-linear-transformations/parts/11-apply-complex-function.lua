-- ApplyComplexFunction: the plane under z -> z^2 / 2.
--
-- Adapted from 3Blue1Brown's "Linear transformations and matrices"
-- (_2016/eola/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.complex-function'

return function(scene)
  scene:section('Squishing and morphing space', { source = 134 })
  scene:clear()
  C.play(scene, C.half_square)
end
