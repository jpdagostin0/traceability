-- HowBasisVectorMultiplicationPullsOutColumns: a matrix times (1, 0) is
-- its first column, times (0, 1) its second.
--
-- Adapted from 3Blue1Brown's "How (and why) to raise e to the power of a
-- matrix | DE6" (_2021/matrix_exp.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

local unpack = unpack or table.unpack

return function(scene)
  scene:section('Basis vectors pull out columns', { source = 646 })
  scene:clear()
  -- Setup
  local plane = m.NumberPlane({ x_range = { -3, 3, 1 }, y_range = { -1, 2, 1 } })
  plane:scale(2.5)
  plane:shift(m.DOWN * 1.5)
  local b_plane = plane:copy()
  b_plane:set_color(m.GREY_B)
  plane:add_coordinate_labels()
  scene:add(b_plane, plane)
  local matrix = m.Matrix({ { 'a', 'b' }, { 'c', 'd' } }, { h_buff = 0.8 })
  matrix:to_corner(m.UL)
  matrix:to_edge(m.LEFT, m.MED_SMALL_BUFF)
  matrix:add_background_rectangle()
  scene:add(matrix)
  local origin = plane:c2p(0, 0)
  local basis_vectors = m.VGroup(m.Arrow(origin, plane:c2p(1, 0), { buff = 0, color = m.GREEN }),
    m.Arrow(origin, plane:c2p(0, 1), { buff = 0, color = m.RED }))
  local bhb = 0.2
  local basis_labels = m.VGroup(m.Matrix({ { '1' }, { '0' } }, { bracket_h_buff = bhb }),
    m.Matrix({ { '0' }, { '1' } }, { bracket_h_buff = bhb }))
  local colors = { m.GREEN, m.RED }
  for i, dir in ipairs({ m.UR, m.RIGHT }) do
    local label = basis_labels[i]
    label:scale(0.7)
    label:set_color(colors[i])
    label:add_background_rectangle()
    label:next_to(basis_vectors[i]:get_end(), dir)
  end

  -- Show products
  local copies = basis_labels:copy()
  local rhss = m.VGroup(m.Matrix({ { 'a' }, { 'c' } }, { bracket_h_buff = bhb }),
    m.Matrix({ { 'b' }, { 'd' } }, { bracket_h_buff = bhb }))
  local function show_basis_product(index, mat)
    local copy = copies[index]
    copy:match_height(mat)
    copy:next_to(mat, m.RIGHT, m.SMALL_BUFF)
    local equals = m.Tex('=')
    equals:next_to(copy, m.RIGHT, m.SMALL_BUFF)
    local rhs = rhss[index]
    rhs:next_to(equals, m.RIGHT, m.SMALL_BUFF)
    rhs:set_color(colors[index])
    local rhs_br = m.BackgroundRectangle(rhs)
    for _, e in ipairs(rhs:get_entries().submobjects) do e:set_opacity(0) end
    scene:play(m.FadeIn(basis_labels[index], { shift = m.RIGHT }), m.GrowArrow(basis_vectors[index]),
      m.FadeIn(copy), m.FadeIn(equals), m.FadeIn(rhs_br), m.FadeIn(rhs:get_brackets()))
    local col_rect = m.SurroundingRectangle(copy:get_entries(), { stroke_width = 2, buff = 0.1 })
    local last
    local column = mat:get_columns()[index]
    for k = 1, 2 do
      local row_rect = m.SurroundingRectangle(mat:get_rows()[k], { stroke_width = 2, buff = 0.1 })
      local anims = { m.FadeIn(row_rect), column[k]:animate():set_color(colors[index]),
        rhs:get_entries()[k]:animate():set_opacity(1) }
      if k == 1 then anims[#anims + 1] = m.ShowCreation(col_rect) end
      if last then anims[#anims + 1] = m.FadeOut(last) end
      scene:play(unpack(anims))
      last = row_rect
    end
    scene:play(m.FadeOut(last), m.FadeOut(col_rect))
  end
  local low_matrix = matrix:copy()
  show_basis_product(1, matrix)
  scene:wait()
  scene:play(low_matrix:animate():shift(m.DOWN * 2.5))
  show_basis_product(2, low_matrix)
  scene:wait()
end
