-- ColumnsToBasisVectors (chapter3.py), which the video cuts in after the
-- matrix-vector recap: a matrix in the corner whose columns fly to where
-- i-hat and j-hat land, then the vector built as the scaled sum of the moved
-- basis vectors. The video joins it once i-hat has landed, so `skip_first`
-- jumps over the first step.
--
-- Adapted from 3Blue1Brown's "Linear transformations and matrices"
-- (_2016/eola/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local E = require 'parts.eola'

local C = {}

function C.columns_to_basis_vectors(scene, transposed_matrix, vector_coords, opts)
  opts = opts or {}
  local lt = scene:setup_linear_transformation()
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

  local vector = m.Matrix(vector_coords)
  vector:get_entries():set_color(m.YELLOW)
  vector:set_height(matrix_mob:get_height())
  vector:next_to(matrix_mob, m.RIGHT)
  lt:add_foreground_mobject(m.BackgroundRectangle(vector), vector)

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

  if opts.skip_first then scene:force_skipping() end
  scene:wait()
  lt:apply_transposed_matrix(E.transpose(transform_matrix1), {
    added_anims = { m.Transform(i_coords_start, i_coords_end, arc) }, path_arc = math.pi / 2 })
  if opts.skip_first then scene:revert_to_original_skipping_status() end
  lt:add_foreground_mobject(i_coords_start)
  lt:apply_transposed_matrix(E.transpose(transform_matrix2), {
    added_anims = { m.Transform(j_coords_start, j_coords_end, arc) }, path_arc = math.pi / 2 })
  lt:add_foreground_mobject(j_coords_start)
  scene:wait()

  -- scale_and_add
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
