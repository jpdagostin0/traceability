-- ShowMatrix: i-hat and j-hat each land on a number; those two numbers are
-- the columns of a 1x2 matrix.
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local P = require 'parts.two-d-to-1d'

return function(scene)
  scene:section('Where i-hat and j-hat land', { source = 325 })
  local lts, number_line = P.setup(scene)
  lts:apply_transposed_matrix(P.T_MATRIX)
  scene:play(m.Write(number_line:get_number_mobjects()))

  scene:section('A 1 by 2 matrix', { source = 336 })
  for _, t in ipairs({ { lts.i_hat, 'i', m.UP }, { lts.j_hat, 'j', m.DOWN } }) do
    local vect = t[1]
    local n = math.floor(vect:get_end()[1] + 0.5)
    vect.words = m.VGroup(m.TexText('$\\hat{\\' .. t[2] .. 'math}$ lands on'), m.TexText(tostring(n)))
    vect.words:arrange(m.RIGHT, 0.15)
    vect.words:next_to(vect:get_end(), t[3], m.LARGE_BUFF)
    vect.words:set_color(vect:get_color())
  end
  local matrix = m.Matrix({ { 1, 2 } })
  local matrix_words = m.TexText('Transformation matrix: ')
  local matrix_group = m.VGroup(matrix_words, matrix)
  matrix_group:arrange(m.RIGHT)
  matrix_group:to_edge(m.UP)
  local entries = matrix:get_entries()

  scene:play(m.Write(matrix_words), m.Write(matrix:get_brackets()), { run_time = 1 })
  for i, vect in ipairs({ lts.i_hat, lts.j_hat }) do
    scene:play(m.Write(vect.words, { run_time = 1 }),
      m.ApplyMethod(vect, function(v) v:shift(m.UP * 0.5) end, { rate_func = m.there_and_back }))
    scene:wait()
    scene:play(vect.words[2]:copy():animate():move_to(entries[i]))
    scene:wait()
  end
end
