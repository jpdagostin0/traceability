-- The summary (9:44 to 10:41). chapter3.py has no scene class for it; the
-- video replays its own clips here, so this part replays the file's
-- SimpleLinearTransformationScene and ColumnsToBasisVectors under the recap.
--
-- Adapted from 3Blue1Brown's "Linear transformations and matrices"
-- (_2016/eola/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.columns'
local simple = require 'parts.simple-linear'

return function(scene)
  scene:section('To sum up', { source = 584 })
  scene:clear()
  simple(scene, { { 2, 1 }, { 1, 2 } })
  scene:section('Matrices describe them', { source = 602 })
  scene:clear()
  local lt = scene:setup_linear_transformation({ clear = false })
  local vector = C.move_matrix_columns(scene, lt, { { 3, 1 }, { 1, 2 } }, { -1, 2 })
  C.scale_and_add(scene, lt, vector, { -1, 2 })
  scene:section('Every matrix is a transformation', { source = 615 })
  scene:clear()
  lt = scene:setup_linear_transformation({ clear = false })
  C.move_matrix_columns(scene, lt, { { 1, 2 }, { 3, 1 } })
end
