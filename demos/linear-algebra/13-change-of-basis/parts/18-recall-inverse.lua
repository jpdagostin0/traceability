-- RecallInverse: the inverse of the change of basis matrix plays the
-- transformation backwards; its columns are (1/3, -1/3) and (1/3, 2/3).
--
-- Adapted from 3Blue1Brown's "Change of basis" (_2016/eola/chapter9.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local J = require 'parts.jennifer'

return function(scene)
  scene:section('Take the inverse', { source = 452 })
  local S = J.jennifer_scene(scene)
  local matrix = m.Matrix(J.COB)
  matrix:set_column_colors(m.X_COLOR, m.Y_COLOR)
  matrix:add_background_rectangle()
  matrix:to_corner(m.UL, m.MED_LARGE_BUFF)
  local inverse_exponent = m.Tex('-1')
  inverse_exponent:next_to(matrix:get_corner(m.UR), m.RIGHT)
  inverse_exponent:add_background_rectangle()
  local brace = m.Brace(m.VGroup(matrix, inverse_exponent))
  local inverse_word = m.TexText('Inverse')
  inverse_word:next_to(brace, m.DOWN, m.SMALL_BUFF)
  inverse_word:add_background_rectangle()

  local equals = m.Tex('=')
  equals:add_background_rectangle()
  local inv_matrix = m.Matrix({ { '1/3', '1/3' }, { '-1/3', '2/3' } }, { h_buff = 1.8 })
  inv_matrix:set_height(matrix:get_height())
  inv_matrix:add_background_rectangle()
  equals:next_to(matrix, m.RIGHT, 0.7)
  inv_matrix:next_to(equals, m.RIGHT, m.MED_SMALL_BUFF)

  scene:add_foreground_mobject(matrix)
  scene:apply_transposed_matrix(J.T_COB)
  scene:play(m.GrowFromCenter(brace), m.Write(inverse_word), m.Write(inverse_exponent))
  scene:add_foreground_mobject(brace, inverse_word, inverse_exponent)
  scene:wait()
  scene:section('Playing it backwards', { source = 463 })
  scene:apply_inverse_transpose(J.T_COB)
  scene:wait()
  local copy = matrix:copy()
  scene:play(m.Write(equals), m.Transform(copy, inv_matrix))
  scene:remove(copy)
  scene:add_foreground_mobject(equals, inv_matrix)
  scene:wait()
  scene:section('Its columns', { source = 478 })
  for _, mob in ipairs({ S.plane, S.i_hat, S.j_hat }) do scene:add(mob:copy():fade(0.7)) end
  scene:apply_transposed_matrix(J.T_COB)
  scene:play(m.FadeIn(S.jenny))
  scene:play(m.ApplyMethod(S.jenny, function(c) c:change_mode('speaking') end))
  local entries = inv_matrix:get_mob_matrix()
  local function pulse(k)
    return m.ApplyMethod(entries[1][k], function(c) c:scale(1.2) end, { rate_func = m.there_and_back }),
      m.ApplyMethod(entries[2][k], function(c) c:scale(1.2) end, { rate_func = m.there_and_back })
  end
  inv_matrix:set_column_colors(m.X_COLOR)
  scene:play(pulse(1))
  scene:wait()
  inv_matrix:set_column_colors(m.X_COLOR, m.Y_COLOR)
  scene:play(pulse(2))
  scene:wait()
end
