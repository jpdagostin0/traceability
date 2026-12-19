-- CrazyTransformation: the plane under z -> sin(z)^2 + sinh(z).
--
-- Adapted from 3Blue1Brown's "Linear transformations and matrices"
-- (_2016/eola/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.complex-function'

return function(scene)
  scene:section('Arbitrary transformations', { source = 146 })
  scene:clear()
  C.play(scene, C.crazy)
end
