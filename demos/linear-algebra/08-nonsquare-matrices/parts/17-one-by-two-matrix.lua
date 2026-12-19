-- TwoDTo1DTransform's show_matrix: i-hat lands on 1 and j-hat on 2, the
-- entries of the 1x2 matrix [1 2]. The part replays the transformation to
-- its end first, as the video cuts back to that scene.
--
-- Adapted from 3Blue1Brown's "Nonsquare matrices as transformations between
-- dimensions" (_2016/eola/footnote2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local P = require 'parts.two-d-to-1d'

return function(scene)
  scene:section('A 1x2 matrix', { source = 224 })
  local lts = P.setup(scene)
  local line = P.number_line()
  scene:add(line)
  scene:force_skipping()
  lts:apply_transposed_matrix(P.T_MATRIX)
  scene:add(line:get_number_mobjects())
  scene:revert_to_original_skipping_status()
  -- The vectors drawn over the line.
  scene:add(lts.i_hat, lts.j_hat)

  local words = {}
  for k, spec in ipairs({ { lts.i_hat, 'i', m.UP }, { lts.j_hat, 'j', m.DOWN } }) do
    local vect = spec[1]
    local color = vect:get_color()
    local lands = m.TexText('$\\hat\\' .. spec[2] .. 'math$ lands on', { color = color })
    local number = m.Tex(tostring(math.floor(vect:get_end()[1] + 0.5)), { color = color })
    local group = m.VGroup(lands, number):arrange(m.RIGHT, 0.2)
    group:next_to(vect:get_end(), spec[3], m.LARGE_BUFF)
    words[k] = { group = group, number = number }
  end
  local matrix = m.Matrix({ { 1, 2 } })
  local matrix_words = m.TexText('Transformation matrix: ')
  local matrix_group = m.VGroup(matrix_words, matrix)
  matrix_group:arrange(m.RIGHT, m.MED_SMALL_BUFF)
  matrix_group:to_edge(m.UP)
  matrix_group:add_background_rectangle()
  local entries = matrix:get_entries()

  scene:play(m.Write(matrix_words), m.Write(matrix:get_brackets()), m.FadeIn(matrix_group.background_rectangle))
  for k, vect in ipairs({ lts.i_hat, lts.j_hat }) do
    scene:play(vect:animate():rotate(math.pi / 12), { rate_func = m.wiggle })
    scene:play(m.Write(words[k].group))
    scene:wait()
    scene:play(words[k].number:copy():animate():move_to(entries[k]))
    scene:wait()
  end
end
