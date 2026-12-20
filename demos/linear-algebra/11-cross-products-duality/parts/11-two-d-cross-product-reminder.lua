-- The 2D cross product, recalled (the video reuses a shot of
-- chapter8.py's Define2dCrossProduct; no class in chapter8p2.py): v and w
-- as the columns of a matrix, whose determinant is the signed area of
-- their parallelogram.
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
  local v_coords, w_coords = { 3, 1 }, { 1, 2 }
  local v = scene:add_vector(v_coords, { color = C.V_COLOR })
  local w = scene:add_vector(w_coords, { color = C.W_COLOR })
  local v_label = scene:get_vector_label(v, C.vect_tex('v'), { color = C.V_COLOR })
  local w_label = scene:get_vector_label(w, C.vect_tex('w'), { color = C.W_COLOR })
  scene:play(m.Write(v_label), m.Write(w_label))

  scene:section('Columns of a matrix', { source = 230 })
  local matrix = m.Matrix({ { v_coords[1], w_coords[1] }, { v_coords[2], w_coords[2] } })
  matrix:set_column_colors(C.V_COLOR, C.W_COLOR)
  matrix:to_corner(m.UL):shift(m.RIGHT * 1.2)
  local det_text = m.get_det_text(matrix, 5)
  local backing = m.BackgroundRectangle(m.VGroup(matrix, det_text))
  scene:play(m.FadeIn(backing), m.Write(matrix:get_brackets()))
  local cols = matrix:get_columns()
  scene:play(m.TransformFromCopy(v_label, cols[1]))
  scene:wait()
  scene:play(m.TransformFromCopy(w_label, cols[2]))
  scene:section('Just the determinant', { source = 239 })
  scene:play(m.Write(m.VGroup(det_text.det, det_text.l_paren, det_text.r_paren)))
  scene:wait(2)
  scene:play(m.Write(det_text.eq), m.Write(det_text.result))
  scene:wait(2)

  scene:section('Area of a parallelogram', { source = 249 })
  local para = m.Polygon(m.ORIGIN, m.vec(3, 1, 0), m.vec(4, 3, 0), m.vec(1, 2, 0), {
    color = m.BLUE, fill_color = m.BLUE, fill_opacity = 0.4, stroke_width = 2 })
  local area = m.TexText('Area')
  area:move_to(para):add_background_rectangle()
  scene:play(m.FadeIn(para), m.Write(area))
  scene:wait(2)
  scene:play(m.Indicate(det_text.result))
  scene:wait(4)
end
