-- TransformManyVectorsAsPoints: the same vectors seen as the points at their
-- tips.
--
-- Adapted from 3Blue1Brown's "Linear transformations and matrices"
-- (_2016/eola/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local many_vectors = require 'parts.many-vectors'

return function(scene)
  scene:section('Vectors as points', { source = 94 })
  scene:clear()
  many_vectors(scene, true)
end
