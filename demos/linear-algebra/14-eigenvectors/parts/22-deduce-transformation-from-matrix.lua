-- DeduceTransformationFromMatrix: reading the columns as where i-hat and j-hat land leans on the coordinate system.
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Columns as landing spots', { source = 289 })
  scene:setup_linear_transformation()
  local t = { { 3, 0 }, { 1, 2 } }
  local matrix = C.transpose(t)
  local matrix_mob = m.Matrix(matrix)
  matrix_mob:to_corner(m.UL)
  matrix_mob:add_background_to_entries()
  local columns = matrix_mob:get_columns()
  columns[1]:set_color(m.X_COLOR)
  columns[2]:set_color(m.Y_COLOR)
  local brackets = matrix_mob:get_brackets()
  local matrix_background = m.BackgroundRectangle(matrix_mob)
  scene:add_foreground_mobject(matrix_background, matrix_mob)
  local new_i, new_j = m.Vector(t[1]), m.Vector(t[2])
  local i_label = m.vector_coordinate_label(new_i, { color = m.X_COLOR })
  local j_label = m.vector_coordinate_label(new_j, { color = m.Y_COLOR })
  local i_start = m.VGroup(matrix_background:copy(), columns[1]:copy(), brackets:copy())
  local i_end = m.VGroup(m.BackgroundRectangle(i_label), i_label:get_entries(), i_label:get_brackets())
  local j_start = m.VGroup(matrix_background:copy(), columns[2]:copy(), brackets:copy())
  local j_end = m.VGroup(m.BackgroundRectangle(j_label), j_label:get_entries(), j_label:get_brackets())
  local first = { { matrix[1][1], 0 }, { matrix[2][1], 1 } }
  local second = C.matmul(matrix, C.inverse(first))
  local arc = { path_arc = math.pi / 2 }
  scene:wait()
  scene:apply_transposed_matrix(C.transpose(first), { path_arc = math.pi / 2,
    added_anims = { m.Transform(i_start, i_end, arc) } })
  scene:add_foreground_mobject(i_start)
  scene:apply_transposed_matrix(C.transpose(second), { path_arc = math.pi / 2,
    added_anims = { m.Transform(j_start, j_end, arc) } })
  scene:add_foreground_mobject(j_start)
  scene:wait()
  local words = C.boxed(C.text('This gives too much weight \\\\ to our coordinate system'))
  words:next_to(m.ORIGIN, m.DL, m.MED_SMALL_BUFF)
  words:shift_onto_screen()
  scene:play(m.Write(words))
  scene:wait()
end
