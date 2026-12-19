-- SneakyNonlinearTransformation: the origin stays and the grid lines look
-- straight...
--
-- Adapted from 3Blue1Brown's "Linear transformations and matrices"
-- (_2016/eola/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local N = require 'parts.nonlinear'
local sneaky = require 'parts.sneaky'

return function(scene)
  scene:section('A sneaky one', { source = 182 })
  scene:clear()
  N.play(scene, sneaky, '\\dots')
end
