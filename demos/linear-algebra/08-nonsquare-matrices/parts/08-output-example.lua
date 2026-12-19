-- The example output in space: i-hat lands on (2, -1, -2) and j-hat on
-- (0, 1, 1). A redrawn OutputIn3d (not in footnote2.py), with the matrix of
-- DescribeColumnsInSpecificTransformation in the corner.
--
-- Adapted from 3Blue1Brown's "Nonsquare matrices as transformations between
-- dimensions" (_2016/eola/footnote2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('i-hat to (2, -1, -2), j-hat to (0, 1, 1)', { source = 93 })
  scene:clear()
  C.space(scene, { theta = -50 * m.DEGREES, zoom = 0.85, focus = { 0, 0, -0.5 } })
  local axes = C.axes(5)
  local grid = C.grid(2)
  local basis = C.basis(false)
  grid:apply_matrix(C.M32_3D)
  basis:apply_matrix(C.M32_3D)
  grid:fade(0.4)
  local matrix = m.Matrix(C.M32, { font_size = 40 })
  matrix:set_column_colors(m.X_COLOR, m.Y_COLOR)
  matrix:add_background_rectangle({ buff = 0.15, fill_opacity = 0.85 })
  matrix:to_corner(m.UL, 0.3):fix_in_frame()
  local i_label = m.Tex('(2, -1, -2)', { color = m.X_COLOR, font_size = 36 })
  i_label:move_to(m.vec(2, -1, -2) + m.vec(0.6, 0, -0.4))
  local j_label = m.Tex('(0, 1, 1)', { color = m.Y_COLOR, font_size = 36 })
  j_label:move_to(m.vec(0, 1, 1) + m.vec(0, 0, 0.5))

  scene:add(axes)
  scene:play(m.FadeIn(grid), m.FadeIn(matrix))
  scene:begin_ambient_camera_rotation(0.05)
  local columns = matrix:get_columns()
  scene:play(m.GrowArrow(basis[1]), m.Indicate(columns[1], { color = m.X_COLOR }))
  scene:play(m.Write(i_label))
  scene:wait(2)
  scene:play(m.GrowArrow(basis[2]), m.Indicate(columns[2], { color = m.Y_COLOR }))
  scene:play(m.Write(j_label))
  scene:wait(4)
  scene:stop_ambient_camera_rotation()
end
