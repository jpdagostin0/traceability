-- ColumnsToBasisVectors: the columns of [3 1; 1 2] are where i-hat and j-hat
-- land, and the matrix times (-1, 2) is -1 times the first plus 2 times the
-- second.
--
-- Adapted from 3Blue1Brown's "Linear transformations and matrices"
-- (_2016/eola/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.columns'

local T_MATRIX = { { 3, 1 }, { 1, 2 } }
local VECTOR_COORDS = { -1, 2 }

return function(scene)
  scene:section('Columns as transformed basis vectors', { source = 470 })
  scene:clear()
  local lt = scene:setup_linear_transformation({ clear = false })
  local vector = C.move_matrix_columns(scene, lt, T_MATRIX, VECTOR_COORDS)
  C.scale_and_add(scene, lt, vector, VECTOR_COORDS)
  scene:wait(3)
end
