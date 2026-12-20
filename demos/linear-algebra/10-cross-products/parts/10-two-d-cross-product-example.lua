-- TwoDCrossProductExample: v = (-3, 1), w = (2, 1); the determinant is
-- -3 * 1 - 2 * 1 = -5: area 5, negative because v is on the left of w.
--
-- Adapted from 3Blue1Brown's "Cross products" (_2016/eola/chapter8.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local D = require 'parts.define'

local V_TEX, W_TEX = C.vect_tex('v', 'w')

local function show_transformation(scene, v, w)
  local basis = scene:get_basis_vectors()
  local i_hat, j_hat = basis[1], basis[2]
  scene:play(m.Create(i_hat), m.Create(j_hat))
  scene:add_unit_square({ animate = true, opacity = 0.2 })
  local a, b = v:get_end(), w:get_end()
  scene:apply_transposed_matrix({ { a[1], a[2] }, { b[1], b[2] } }, {
    added_anims = { m.Transform(i_hat, v:copy()), m.Transform(j_hat, w:copy()) },
  })
end

return function(scene)
  scene:section('Example: v = (-3, 1), w = (2, 1)', { source = 224 })
  scene:clear()
  local st = D.new(scene, { v_coords = { -3, 1 }, w_coords = { 2, 1 } })
  scene.plane:fade()
  local v = m.Vector(st.v_coords, { color = C.V_COLOR })
  local w = m.Vector(st.w_coords, { color = C.W_COLOR })
  v.coords = m.Matrix(st.v_coords)
  w.coords = m.Matrix(st.w_coords)
  v.coords:next_to(v:get_end(), m.LEFT)
  w.coords:next_to(w:get_end(), m.RIGHT)
  v.coords:set_color(C.V_COLOR)
  w.coords:set_color(C.W_COLOR)
  for _, coords in ipairs({ v.coords, w.coords }) do
    coords.background_rectangle = m.BackgroundRectangle(coords)
    coords:add_to_back(coords.background_rectangle)
  end
  v.label = scene:get_vector_label(v, 'v', { direction = 'left', color = C.V_COLOR })
  w.label = scene:get_vector_label(w, 'w', { direction = 'right', color = C.W_COLOR })

  local matrix = D.matrix_of(st)
  matrix:set_column_colors(C.V_COLOR, C.W_COLOR)
  local matrix_background = m.BackgroundRectangle(matrix)
  local columns = matrix:get_columns()
  local det_text = m.get_det_text(matrix)
  local cross_product = m.Tex(V_TEX, '\\times', W_TEX, '=')
  cross_product:set_color_by_tex(V_TEX, C.V_COLOR)
  cross_product:set_color_by_tex(W_TEX, C.W_COLOR)
  cross_product:add_background_rectangle()
  local full_det = m.VGroup(matrix_background, det_text, matrix)
  local equation_start = m.VGroup(cross_product, full_det)
  equation_start:arrange(m.RIGHT)
  equation_start:next_to(m.ORIGIN, m.DOWN):to_edge(m.LEFT)

  for _, vect in ipairs({ v, w }) do
    scene:play(m.Create(vect), m.Write(vect.coords), m.Write(vect.label))
    scene:wait()
  end
  local brackets = matrix:get_brackets()
  scene:play(
    m.Transform(v.coords, m.VGroup(matrix_background:copy(), columns[1]:copy(), brackets:copy())),
    m.Transform(w.coords, m.VGroup(matrix_background:copy(), columns[2]:copy(), brackets:copy()))
  )
  scene:remove(v.coords, w.coords)
  scene:add(matrix_background, matrix)
  scene:play(m.Write(det_text), m.Write(cross_product))

  local mm = matrix:get_mob_matrix()
  local v1, v2, w1, w2 = mm[1][1], mm[2][1], mm[1][2], mm[2][2]
  local det = st.v_coords[1] * st.w_coords[2] - st.v_coords[2] * st.w_coords[1]
  local equals, dot1, minus, dot2 = m.Tex('='), m.Tex('\\cdot'), m.Tex('-'), m.Tex('\\cdot')
  local equals_result = m.Tex(string.format('=%d', det))
  local t = { v1 = v1:copy(), w2 = w2:copy(), w1 = w1:copy(), v2 = v2:copy() }
  local equation_end = m.VGroup(equals, t.v1, dot1, t.w2, minus, t.w1, dot2, t.v2, equals_result)
  equation_end:arrange(m.RIGHT)
  equation_end:next_to(equation_start, m.RIGHT)
  local syms_rect = m.BackgroundRectangle(equation_end)
  local syms = m.VGroup(syms_rect, equals, dot1, minus, dot2)

  scene:play(m.Write(syms),
    m.Transform(m.VGroup(v1, w2):copy(), m.VGroup(t.v1, t.w2),
      { rate_func = m.squish_rate_func(m.smooth, 0, 1 / 3), path_arc = math.pi / 2 }),
    m.Transform(m.VGroup(v2, w1):copy(), m.VGroup(t.v2, t.w1),
      { rate_func = m.squish_rate_func(m.smooth, 2 / 3, 1), path_arc = math.pi / 2 }),
    { run_time = 3 })
  scene:add(t.v1, t.w2, t.v2, t.w1)
  scene:wait()
  scene:play(m.Write(equals_result))

  scene:add_foreground_mobject(cross_product, matrix_background, det_text, matrix, syms_rect, equals, t.v1, dot1,
    t.w2, minus, t.w1, dot2, t.v2, equals_result)
  scene:add_foreground_mobject(v, w, v.label, w.label)
  scene:section('The parallelogram has area 5', { source = 241 })
  show_transformation(scene, v, w)
  local det_sym = m.Tex(tostring(math.abs(det)))
  det_sym:scale(1.5)
  det_sym:next_to(v:get_end() + w:get_end(), m.DR, m.MED_SMALL_BUFF / 2)
  local arc = C.get_arc(v, w, 1)
  arc:set_color(m.RED)
  scene:play(m.Write(det_sym))
  scene:play(m.Create(arc))
  scene:wait()
end
