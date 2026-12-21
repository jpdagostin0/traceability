-- The 2D cross product, recalled: the video replays shots of chapter8.py's
-- Define2dCrossProduct (no class in chapter8p2.py) with v = (3, 1) and
-- w = (2, -1): v x w = det of the matrix with columns v and w, the signed
-- area of their parallelogram (initial_definition and the end of
-- transform_square, without the transformation in between).
--
-- Adapted from 3Blue1Brown's "Cross products in the light of linear
-- transformations" (_2016/eola/chapter8p2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('The 2D cross product', { source = 224 })
  scene:clear()
  scene:setup_linear_transformation({ show_basis_vectors = false })
  scene.plane:fade()
  local v_coords, w_coords = { 3, 1 }, { 2, -1 }
  local v = scene:add_vector(v_coords, { color = C.V_COLOR })
  local w = scene:add_vector(w_coords, { color = C.W_COLOR })
  scene:forget(v, w)
  v.label = scene:label_vector(v, 'v', { color = C.V_COLOR, direction = 'left' })
  w.label = scene:label_vector(w, 'w', { color = C.W_COLOR, direction = 'right' })
  v.coord_array = m.vector_coordinate_label(v, { color = C.V_COLOR })
  w.coord_array = m.vector_coordinate_label(w, { color = C.W_COLOR })
  scene:play(m.Write(v.coord_array, { run_time = 1 }), m.Write(w.coord_array, { run_time = 1 }))

  scene:section('Columns of a matrix', { source = 230 })
  local times = m.Tex('\\times')
  local v_target, w_target = v.label:copy(), w.label:copy()
  local cross_product = m.VGroup(v_target, times, w_target)
  cross_product:arrange(m.RIGHT)
  local matrix = m.Matrix({ { v_coords[1], w_coords[1] }, { v_coords[2], w_coords[2] } })
  matrix:set_column_colors(C.V_COLOR, C.W_COLOR)
  local det_text = m.get_det_text(matrix, nil, { background_rect = true })
  local equals = m.Tex('=')
  equals:add_background_rectangle()
  local equation = m.VGroup(cross_product, equals, m.VGroup(det_text, matrix))
  equation:arrange(m.RIGHT)
  equation:to_corner(m.UL)
  local matrix_background = m.BackgroundRectangle(matrix)
  local cross_background = m.BackgroundRectangle(cross_product)
  scene:play(m.FadeIn(cross_background), m.TransformFromCopy(v.label, v_target),
    m.TransformFromCopy(w.label, w_target), m.Write(times))
  scene:wait()
  scene:play(m.Create(matrix_background), m.Write(matrix:get_brackets()), { run_time = 1 })
  local columns = matrix:get_columns()
  scene:play(m.TransformFromCopy(v.coord_array:get_entries(), columns[1]))
  scene:play(m.TransformFromCopy(w.coord_array:get_entries(), columns[2]))
  scene:remove(matrix:get_brackets(), columns[1], columns[2])
  matrix:add_to_back(matrix_background)
  scene:add(matrix)

  scene:section('Just the determinant', { source = 239 })
  scene:play(m.Write(equals), m.Write(det_text))
  scene:wait(2)

  scene:section('Area of a parallelogram', { source = 249 })
  scene:add_unit_square({ opacity = 0.2 })
  local square = scene.square
  square:apply_function(scene:get_transposed_matrix_transformation({ v_coords, w_coords }))
  scene:play(m.Create(square))
  local brace = m.Brace(det_text)
  local area_words = brace:get_text('Area of this parallelogram')
  area_words:add_background_rectangle()
  local area_arrow = m.Arrow(area_words:get_bottom(), square:get_center(), { color = m.WHITE })
  scene:play(m.GrowFromCenter(brace), m.Write(area_words), m.Create(area_arrow))
  scene:wait()
  local pm = m.VGroup(m.Tex('+'), m.Tex('-'))
  pm:set_color_by_gradient(m.GREEN, m.RED)
  pm:arrange(m.DOWN, m.SMALL_BUFF)
  pm:add_to_back(m.BackgroundRectangle(pm))
  pm:next_to(area_words, m.LEFT, nil, m.DOWN)
  scene:play(m.GrowFromPoint(pm, square:get_center(), { path_arc = -math.pi / 2 }))
  scene:wait(2)
end
