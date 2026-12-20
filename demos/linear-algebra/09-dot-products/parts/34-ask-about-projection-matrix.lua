-- AskAboutProjectionMatrix: the projection's 1x2 matrix is where i-hat and
-- j-hat land.
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Which 1 by 2 matrix?', { source = 514 })
  scene:clear()
  local matrix = m.Matrix({ { '?', '?' } })
  matrix:set_column_colors(m.X_COLOR, m.Y_COLOR)
  local words = m.TexText('Projection matrix:')
  m.VGroup(words, matrix):arrange(m.RIGHT, m.MED_SMALL_BUFF):shift(m.UP)
  local entries = matrix:get_entries()
  local basis_words = {}
  for i, t in ipairs({ { 'i', m.UP, m.X_COLOR }, { 'j', m.DOWN, m.Y_COLOR } }) do
    local b_words = m.TexText('Where', C.hat(t[1]), 'lands', { arg_separator = ' ' })
    local q_mark = entries[i]
    b_words:next_to(q_mark, t[2], 1.5)
    local from = t[2][2] > 0 and b_words:get_bottom() or b_words:get_top()
    local to = t[2][2] > 0 and q_mark:get_top() or q_mark:get_bottom()
    b_words.arrow = m.Arrow(from, to, { color = t[3] })
    b_words:set_color(t[3])
    basis_words[i] = b_words
  end
  scene:play(m.Write(words), m.Write(matrix))
  scene:wait()
  for _, b_words in ipairs(basis_words) do
    scene:play(m.Write(b_words), m.ShowCreation(b_words.arrow))
  end
  scene:wait()
end
