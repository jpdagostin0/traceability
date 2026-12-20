-- ChangeOfBasisExample: our misconception of her (-1, 2), -1 i-hat + 2
-- j-hat, carried by the matrix to -1 b1 + 2 b2, the vector she meant.
--
-- Adapted from 3Blue1Brown's "Change of basis" (_2016/eola/chapter9.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local J = require 'parts.jennifer'

local V_COORDS = { -1, 2 }

return function(scene)
  scene:section('Applying the matrix to (-1, 2)', { source = 358 })
  local S = J.jennifer_scene(scene)
  scene:add(S.plane, S.i_hat, S.j_hat, S.i_hat.label, S.j_hat.label)
  S.j_hat.label:next_to(S.j_hat, m.RIGHT)
  local v = scene:add_vector(V_COORDS)
  local v_coords = m.Matrix(V_COORDS)
  v_coords:scale(0.8)
  v_coords:add_background_rectangle()
  v_coords:to_corner(m.UL)
  v_coords:add_background_to_entries()
  for _, pi in ipairs({ S.you, S.jenny }) do
    pi:change_mode('pondering')
    pi.bubble = J.small_bubble(pi)
    local content = J.add_content(pi.bubble, v_coords:copy())
    pi:add(pi.bubble, content)
  end

  local start_words = m.TexText('How', 'we', 'think of', { arg_separator = ' ' })
  start_words:add_background_rectangle()
  local start_group = m.VGroup(start_words, v_coords)
  start_group:arrange(m.RIGHT, m.MED_SMALL_BUFF)
  start_group:next_to(S.you, m.LEFT, 0)
  start_group:to_edge(m.UP)
  local end_words = m.TexText('How', 'Jennifer', 'thinks of', { arg_separator = ' ' })
  end_words:add_background_rectangle()
  end_words:move_to(start_words, m.RIGHT)

  scene:play(m.Write(start_group), m.FadeIn(S.you))
  scene:add_foreground_mobject(start_group, S.you)

  J.show_linear_combination(S, V_COORDS, { S.i_hat, S.j_hat }, v_coords:get_entries():copy().submobjects)
  scene:section('The same combination of the new basis', { source = 377 })
  scene:play(m.FadeOut(S.i_hat.label), m.FadeOut(S.j_hat.label))
  scene:apply_transposed_matrix(J.T_COB)
  m.VGroup(S.i_hat, S.j_hat):fade()
  scene:add(S.b1, S.b2)
  scene:play(m.Transform(start_words, end_words), m.Transform(S.you, S.jenny),
    m.Write(S.b1.label), m.Write(S.b2.label))
  scene:play(m.Blink(S.you))
  scene:section('The vector she meant', { source = 393 })
  J.show_linear_combination(S, V_COORDS, { S.b1, S.b2 }, v_coords:get_entries():copy().submobjects)
end
