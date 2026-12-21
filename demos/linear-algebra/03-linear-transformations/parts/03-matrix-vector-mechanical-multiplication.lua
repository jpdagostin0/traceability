-- MatrixVectorMechanicalMultiplication (NumericalMatrixMultiplication from
-- once_useful_constructs): the memorised rule, row times column, for
-- [1 -3; 2 4] times (5, 7).
--
-- Adapted from 3Blue1Brown's "Linear transformations and matrices"
-- (_2016/eola/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local LEFT_MATRIX = { { 1, -3 }, { 2, 4 } }
local RIGHT_MATRIX = { { 5 }, { 7 } }

return function(scene)
  scene:section('The memorised rule', { source = 35 })
  scene:clear()
  local left = m.Matrix(LEFT_MATRIX)
  local right = m.Matrix(RIGHT_MATRIX)
  -- get_result_matrix: one TeX part per product, invisible until written.
  local rows = {}
  for a = 1, 2 do
    local parts = {}
    for c = 1, 2 do
      parts[c] = (c == 1 and '' or '+') .. '(' .. LEFT_MATRIX[a][c] .. ')(' .. RIGHT_MATRIX[c][1] .. ')'
    end
    rows[a] = { m.Tex(unpack(parts)) }
  end
  local result = m.MobjectMatrix(rows)

  -- organize_matrices
  local equals = m.Tex('=')
  local everything = m.VGroup(left, right, equals, result)
  everything:arrange(m.RIGHT)
  -- The video plays this under the Introduction's title, smaller than
  -- FRAME_WIDTH - 1 (width and height measured on it).
  everything:set_width(11.1)
  everything:shift(m.DOWN * 0.45)
  local title = m.TexText('Linear transformations', { color = m.YELLOW })
  title:to_edge(m.UP)
  scene:add(title, everything)

  -- animate_product
  local l_matrix, r_matrix, result_matrix = left:get_mob_matrix(), right:get_mob_matrix(), result:get_mob_matrix()
  local radius = l_matrix[1][1]:get_height()
  local circles = m.VGroup(m.VectorizedPoint(l_matrix[1][1]:get_center()), m.VectorizedPoint(r_matrix[1][1]:get_center()))
  scene:add(circles)
  for a = 1, 2 do result_matrix[a][1]:set_color(m.BLACK) end
  local lagging = {}
  for a = 1, 2 do
    for c = 1, 2 do
      l_matrix[a][c]:set_color(m.YELLOW)
      r_matrix[c][1]:set_color(m.YELLOW)
    end
    for c = 1, 2 do
      local start_parts = m.VGroup(l_matrix[a][c]:copy(), r_matrix[c][1]:copy())
      local entry = result_matrix[a][1][c]
      local new_circles = m.VGroup(
        m.Circle({ radius = radius, color = m.GREEN }):move_to(l_matrix[a][c]:get_center()),
        m.Circle({ radius = radius, color = m.GREEN }):move_to(r_matrix[c][1]:get_center()))
      scene:play(m.Transform(circles, new_circles))
      local anims = { m.Transform(start_parts, entry:copy():set_color(m.YELLOW), { path_arc = -math.pi / 2 }) }
      for _, an in ipairs(lagging) do anims[#anims + 1] = an end
      scene:play(unpack(anims))
      entry:set_color(m.YELLOW)
      scene:remove(start_parts)
      lagging = { entry:animate():set_color(m.WHITE) }
    end
    for c = 1, 2 do
      l_matrix[a][c]:set_color(m.WHITE)
      r_matrix[c][1]:set_color(m.WHITE)
    end
  end
  scene:play(m.FadeOut(circles), unpack(lagging))
  scene:wait()
end
