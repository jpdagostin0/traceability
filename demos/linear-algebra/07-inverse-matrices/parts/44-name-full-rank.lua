-- NameFullRank: rank equal to the number of columns: full rank.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Full rank', { source = 569 })
  scene:clear()
  local matrix = m.Matrix({ { 2, 5, 1 }, { 3, 1, 4 }, { -4, 0, 0 } })
  matrix:set_column_colors(C.X, C.Y, C.Z)
  matrix:to_edge(m.UP)
  local brace = m.Brace(matrix)
  local top_words = m.TexText('When', 'rank', '$=$', 'number of columns', { arg_separator = ' ' })
  top_words[2]:set_color(m.MAROON)
  top_words:next_to(brace, m.DOWN, m.SMALL_BUFF)
  local low_words = m.TexText('matrix is', '“full rank”', { arg_separator = ' ' })
  low_words[2]:set_color(m.MAROON)
  low_words:next_to(top_words, m.DOWN)
  m.VGroup(matrix, brace, top_words, low_words):to_corner(m.UL)
  scene:add(matrix)
  scene:play(m.GrowFromCenter(brace), m.Write(top_words))
  scene:wait()
  scene:play(m.Write(low_words))
  scene:wait()
end
