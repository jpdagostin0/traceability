-- ShowMatrixVectorMultiplication: a 3x3 matrix times (x, y, z) is x times
-- the first column plus y times the second plus z times the third.
--
-- Adapted from 3Blue1Brown's "Three-dimensional linear transformations"
-- (_2016/eola/footnote.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local S = require 'parts.space'

return function(scene)
  scene:section('Matrix times vector', { source = 196 })
  scene:clear()
  S.flat_camera(scene)
  local matrix = m.Matrix({ { 0, 1, 2 }, { 3, 4, 5 }, { 6, 7, 8 } })
  local vect = m.Matrix({ 'x', 'y', 'z' })
  vect:set_height(matrix:get_height())
  local columns = {}
  for j = 1, 3 do
    local col = {}
    for i = 1, 3 do col[i] = matrix:get_mob_matrix()[i][j]:copy() end
    columns[j] = m.MobjectMatrix(col)
  end
  local coords = {}
  for i, e in ipairs(vect:get_entries().submobjects) do coords[i] = e:copy() end
  local eq, plus1, plus2 = m.Tex('='), m.Tex('+'), m.Tex('+')
  local everything = m.VGroup(
    matrix, vect, eq,
    coords[1], columns[1], plus1,
    coords[2], columns[2], plus2,
    coords[3], columns[3])
  everything:arrange(m.RIGHT, 0.1)
  everything:set_width(m.FRAME_WIDTH - 1)
  local result = m.VGroup(coords[1], columns[1], plus1, coords[2], columns[2], plus2, coords[3], columns[3])

  local braces = {}
  for _, trip in ipairs({
    { matrix, m.DOWN, 'Transformation' },
    { vect, m.UP, 'Input vector' },
    { result, m.DOWN, 'Output vector' },
  }) do
    local brace = m.Brace(trip[1], trip[2])
    local words = m.TexText(trip[3])
    words:next_to(brace, trip[2])
    brace:add(words)
    braces[#braces + 1] = brace
  end
  local matrix_brace, vect_brace, result_brace = braces[1], braces[2], braces[3]

  scene:play(m.Write(matrix), m.Write(vect), { run_time = 2 })
  scene:play(m.Write(matrix_brace, { run_time = 1 }))
  scene:play(m.Write(vect_brace, { run_time = 1 }))
  local syms = { eq, plus1, plus2 }
  local colors = { S.X_COLOR, S.Y_COLOR, S.Z_COLOR }
  for j = 1, 3 do
    local o_col = m.VGroup()
    for i = 1, 3 do o_col:add(matrix:get_mob_matrix()[i][j]) end
    local start_coord = vect:get_entries()[j]
    local color = colors[j]
    scene:play(start_coord:animate():set_color(m.YELLOW), o_col:animate():set_color(color))
    coords[j]:set_color(m.YELLOW)
    columns[j]:set_color(color)
    scene:play(
      m.Write(columns[j]:get_brackets()),
      m.Transform(o_col:copy(), columns[j]:get_entries(), { path_arc = -math.pi }),
      m.Transform(start_coord:copy(), coords[j], { path_arc = -math.pi }),
      m.Write(syms[j]))
    scene:wait()
  end
  scene:play(m.Write(result_brace, { run_time = 1 }))
  scene:wait()
end
