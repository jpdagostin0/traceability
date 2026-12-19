-- MatrixVectorMultiplicationAbstract: the general matrix [a b; c d] applied
-- to (x, y).
--
-- Adapted from 3Blue1Brown's "Linear transformations and matrices"
-- (_2016/eola/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local P = require 'parts.matrix-vector'

return function(scene)
  scene:section('The general case', { source = 414 })
  scene:clear()
  P.play(scene, true, { label = 421, multiply = 437, result = 442, reposition = { 453, 468 } })
end
