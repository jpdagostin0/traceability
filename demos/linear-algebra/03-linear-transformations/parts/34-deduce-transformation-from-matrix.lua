-- DeduceTransformationFromMatrix: the matrix with columns (1, 2) and (3, 1)
-- as a transformation: i-hat to (1, 2), then j-hat to (3, 1).
--
-- Adapted from 3Blue1Brown's "Linear transformations and matrices"
-- (_2016/eola/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.columns'

return function(scene)
  scene:section('From a matrix to its transformation', { source = 544 })
  scene:clear()
  local lt = scene:setup_linear_transformation({ clear = false })
  C.move_matrix_columns(scene, lt, { { 1, 2 }, { 3, 1 } })
end
