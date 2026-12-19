-- ColumnsRepresentBasisVectors: the columns are where the basis vectors land.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Where the basis vectors land', { source = 544 })
  scene:clear()
  local matrix = m.Matrix({ { 3, 1 }, { 4, 1 } })
  matrix:shift(m.UP)
  local i_words = m.TexText('Where $\\hat{\\imath}$ lands')
  local j_words = m.TexText('Where $\\hat{\\jmath}$ lands')
  i_words:set_color(C.X)
  i_words:next_to(m.ORIGIN, m.LEFT):to_edge(m.UP)
  j_words:set_color(C.Y)
  j_words:next_to(m.ORIGIN, m.RIGHT):to_edge(m.UP)
  scene:add(matrix)
  scene:wait()
  local cols = matrix:get_columns()
  for i, words in ipairs({ i_words, j_words }) do
    local color = i == 1 and C.X or C.Y
    local arrow = m.Arrow(words:get_bottom(), matrix:get_mob_matrix()[1][i]:get_top(), { color = color })
    scene:play(m.Write(words, { run_time = 1 }), m.ShowCreation(arrow),
      m.ApplyMethod(cols[i], function(c) c:set_color(color) end))
  end
  scene:wait()
end
