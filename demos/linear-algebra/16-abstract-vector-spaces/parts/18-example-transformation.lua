-- ExampleTranformationScene (chapter10.py, imported here): grid lines stay parallel and evenly spaced under [3 1; 0 2].
--
-- Adapted from 3Blue1Brown's "Abstract vector spaces"
-- (_2016/eola/chapter11.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local unpack = unpack or table.unpack

-- The video shows a plain transformation here, from the ExampleTranformationScene
-- that chapter11.py imports from chapter10.py: the matrix in the corner, then
-- the grid moving.
local T_MATRIX = { { 3, 0 }, { 1, 2 } }

return function(scene)
  scene:section('Grid lines parallel and evenly spaced', { source = 332 })
  scene:setup_linear_transformation()
  local matrix = m.Matrix({ { T_MATRIX[1][1], T_MATRIX[2][1] }, { T_MATRIX[1][2], T_MATRIX[2][2] } })
  matrix:set_column_colors(m.X_COLOR, m.Y_COLOR)
  matrix:next_to(m.ORIGIN, m.LEFT, m.MED_SMALL_BUFF)
  matrix:to_edge(m.UP)
  matrix:add_background_rectangle()
  scene:add_foreground_mobject(matrix)
  scene:wait()
  scene:apply_transposed_matrix(T_MATRIX)
  scene:wait(2)
end
