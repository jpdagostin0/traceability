-- ColumnsToBasisVectors' methods (chapter3.py; chapter11.py imports the
-- class and the video replays it): a matrix in the corner whose columns fly to
-- where i-hat and j-hat land, moving i-hat first and then j-hat, and a
-- vector built as the scaled sum of the moved basis vectors.
--
-- Adapted from 3Blue1Brown's "Linear transformations and matrices"
-- (_2016/eola/chapter3.py of github.com/3b1b/videos), as in
-- linear-algebra/03's parts/columns.lua. CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local E = {}
function E.transpose(a) return { { a[1][1], a[2][1] }, { a[1][2], a[2][2] } } end
function E.matmul(a, b)
  return {
    { a[1][1] * b[1][1] + a[1][2] * b[2][1], a[1][1] * b[1][2] + a[1][2] * b[2][2] },
    { a[2][1] * b[1][1] + a[2][2] * b[2][1], a[2][1] * b[1][2] + a[2][2] * b[2][2] },
  }
end
function E.inverse(a)
  local det = a[1][1] * a[2][2] - a[1][2] * a[2][1]
  return { { a[2][2] / det, -a[1][2] / det }, { -a[2][1] / det, a[1][1] / det } }
end
function E.scale_from_origin(mob, factor) return mob:scale(factor, { about_point = m.ORIGIN }) end

local C = {}

--- move_matrix_columns: plays the matrix given by `transposed_matrix` in two
--- steps; returns the coordinates' Matrix when `vector_coords` is given.
function C.move_matrix_columns(scene, lt, transposed_matrix, vector_coords)
  local matrix = E.transpose(transposed_matrix)
  local matrix_mob = m.Matrix(matrix)
  matrix_mob:to_corner(m.UL)
  matrix_mob:add_background_to_entries()
  local columns = matrix_mob:get_columns()
  local col1, col2 = columns[1], columns[2]
  col1:set_color(m.X_COLOR)
  col2:set_color(m.Y_COLOR)
  local matrix_brackets = matrix_mob:get_brackets()
  local matrix_background = m.BackgroundRectangle(matrix_mob)
  lt:add_foreground_mobject(matrix_background, matrix_mob)

  local vector
  if vector_coords then
    vector = m.Matrix(vector_coords)
    vector:get_entries():set_color(m.YELLOW)
    vector:set_height(matrix_mob:get_height())
    vector:next_to(matrix_mob, m.RIGHT)
    lt:add_foreground_mobject(m.BackgroundRectangle(vector), vector)
  end

  local new_i = m.Vector({ matrix[1][1], matrix[2][1] })
  local new_j = m.Vector({ matrix[1][2], matrix[2][2] })
  local i_label = m.vector_coordinate_label(new_i, { color = m.X_COLOR })
  local j_label = m.vector_coordinate_label(new_j, { color = m.Y_COLOR })
  local i_coords_start = m.VGroup(matrix_background:copy(), col1:copy(), matrix_brackets:copy())
  local i_coords_end = m.VGroup(m.BackgroundRectangle(i_label), i_label:get_entries(), i_label:get_brackets())
  local j_coords_start = m.VGroup(matrix_background:copy(), col2:copy(), matrix_brackets:copy())
  local j_coords_end = m.VGroup(m.BackgroundRectangle(j_label), j_label:get_entries(), j_label:get_brackets())

  local transform_matrix1 = { { matrix[1][1], 0 }, { matrix[2][1], 1 } }
  local transform_matrix2 = E.matmul(matrix, E.inverse(transform_matrix1))
  local arc = { path_arc = math.pi / 2 }

  scene:wait()
  lt:apply_transposed_matrix(E.transpose(transform_matrix1), {
    added_anims = { m.Transform(i_coords_start, i_coords_end, arc) }, path_arc = math.pi / 2 })
  lt:add_foreground_mobject(i_coords_start)
  lt:apply_transposed_matrix(E.transpose(transform_matrix2), {
    added_anims = { m.Transform(j_coords_start, j_coords_end, arc) }, path_arc = math.pi / 2 })
  lt:add_foreground_mobject(j_coords_start)
  scene:wait()
  return vector
end

--- scale_and_add: the vector's coordinates scale the moved i-hat and
--- j-hat, which add tip to tail.
function C.scale_and_add(scene, lt, vector, vector_coords)
  local i_copy, j_copy = lt.i_hat:copy(), lt.j_hat:copy()
  local i_target = E.scale_from_origin(i_copy:copy(), vector_coords[1]):fade(0.3)
  local j_target = E.scale_from_origin(j_copy:copy(), vector_coords[2]):fade(0.3)
  local entries = vector:copy():get_mob_matrix()
  local coord1, coord2 = entries[1][1], entries[2][1]
  coord1:add_background_rectangle()
  coord2:add_background_rectangle()
  scene:play(m.Transform(i_copy, i_target), coord1:animate():next_to(i_target:get_center(), m.DOWN))
  scene:play(m.Transform(j_copy, j_target), coord2:animate():next_to(j_target:get_center(), m.LEFT))
  local j_group = m.VGroup(j_copy, coord2)
  scene:play(j_group:animate():shift(i_copy:get_end()))
  lt:add_vector(j_copy:get_end())
  scene:wait()
end

return C
