-- TalkThroughChangeOfBasisMatrix: the matrix with columns b1, b2 moves
-- i-hat to b1 and j-hat to b2, what we call (1, 0), (0, 1) to what she does.
--
-- Adapted from 3Blue1Brown's "Change of basis" (_2016/eola/chapter9.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local J = require 'parts.jennifer'

local function mode(pi, name)
  return m.ApplyMethod(pi, function(c) c:change_mode(name) end)
end

--- The pieces of `matrix_copy` (backing, brackets, column `k`) morphing into
--- `coords`; returns the animations and the pieces.
local function column_into(matrix_copy, k, coords)
  -- The copy's own backing (its `background_rectangle` field is the original's).
  local rect = matrix_copy.submobjects[1]
  rect:set_fill(nil, 0)
  local column = m.VGroup(matrix_copy:get_mob_matrix()[1][k], matrix_copy:get_mob_matrix()[2][k])
  local anims = {
    m.Transform(rect, coords.background_rectangle),
    m.Transform(matrix_copy:get_brackets(), coords:get_brackets()),
    m.Transform(column, coords:get_entries()),
  }
  return anims, { rect, matrix_copy:get_brackets(), column }
end

return function(scene)
  scene:section('The change of basis matrix', { source = 339 })
  local S = J.jennifer_scene(scene)
  scene:add(S.plane, S.jenny, S.you)
  S.plane:fade()
  S.jenny_plane:fade()
  for _, pi in ipairs({ S.jenny, S.you }) do pi.bubble = J.small_bubble(pi) end

  local matrix = m.Matrix(J.COB)
  matrix:set_column_colors(m.X_COLOR, m.Y_COLOR)
  matrix:next_to(m.ORIGIN, m.RIGHT, m.MED_SMALL_BUFF):to_edge(m.UP)

  local b1_coords = m.Matrix(J.B1)
  b1_coords:set_color(m.X_COLOR)
  b1_coords:next_to(S.b1:get_end(), m.RIGHT)
  local b2_coords = m.Matrix(J.B2)
  b2_coords:set_color(m.Y_COLOR)
  b2_coords:next_to(S.b2:get_end(), m.UP)
  for _, coords in ipairs({ b1_coords, b2_coords }) do coords:scale(0.7) end

  local basis_coords_pair = m.VGroup(
    m.Matrix({ 1, 0 }):set_color(m.X_COLOR):scale(0.7),
    m.Tex(','),
    m.Matrix({ 0, 1 }):set_color(m.Y_COLOR):scale(0.7))
  basis_coords_pair:arrange(m.RIGHT, nil, { aligned_edge = m.DOWN })
  J.add_content(S.you.bubble, basis_coords_pair)

  -- t_matrix1 (transposed) takes i-hat to b1 and keeps j-hat; the second
  -- step (rows first) is COB times the inverse of the first.
  local t_matrix1 = { J.B1, { 0, 1 } }
  local matrix2 = { { 1.5, -1 }, { 0, 1 } }

  for _, mob in ipairs({ matrix, b1_coords, b2_coords }) do mob:add_background_rectangle() end

  scene:play(m.Write(matrix))
  for _, vect in ipairs({ S.i_hat, S.j_hat }) do
    scene:play(m.ShowCreation(vect), m.Write(vect.label))
  end
  scene:play(mode(S.you, 'pondering'), m.ShowCreation(S.you.bubble), m.Write(basis_coords_pair))
  scene:play(m.Blink(S.you))
  scene:wait()

  scene:add_foreground_mobject(S.jenny, S.you, S.you.bubble, basis_coords_pair, matrix)
  scene:section('i-hat to b1', { source = 344 })
  local anims, pieces = column_into(matrix:copy(), 1, b1_coords)
  table.insert(anims, 1, m.Transform(S.i_hat.label, S.b1.label))
  scene:apply_transposed_matrix(t_matrix1, { added_anims = anims })
  scene:remove(unpack(pieces))
  scene:add_foreground_mobject(b1_coords)
  anims, pieces = column_into(matrix:copy(), 2, b2_coords)
  table.insert(anims, 1, m.Transform(S.j_hat.label, S.b2.label))
  scene:apply_matrix(matrix2, { added_anims = anims })
  scene:remove(unpack(pieces))
  scene:add_foreground_mobject(b2_coords)
  basis_coords_pair.target = basis_coords_pair:copy()
  J.add_content(S.jenny.bubble, basis_coords_pair.target)
  scene:wait()
  scene:section('What she calls (1, 0) and (0, 1)', { source = 353 })
  scene:play(m.FadeOut(b1_coords), m.FadeOut(b2_coords), mode(S.jenny, 'speaking'),
    m.Transform(S.you.bubble, S.jenny.bubble), m.MoveToTarget(basis_coords_pair))
end
