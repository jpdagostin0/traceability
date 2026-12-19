-- MatrixVectorMultiplication: [3 2; -2 1], the columns where i-hat and j-hat
-- land, applied to (5, 7).
--
-- Adapted from 3Blue1Brown's "Linear transformations and matrices"
-- (_2016/eola/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local P = require 'parts.matrix-vector'

return function(scene)
  scene:section('Four numbers', { source = 364 })
  scene:clear()
  P.play(scene, false, { label = 378, multiply = 390, result = 404 })
end
