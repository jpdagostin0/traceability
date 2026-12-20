-- RotationExample: a 90 degree rotation; i-hat lands on (0, 1), j-hat on
-- (-1, 0), and those become the columns of our matrix.
--
-- Adapted from 3Blue1Brown's "Change of basis" (_2016/eola/chapter9.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local T_MATRIX = { { 0, 1 }, { -1, 0 } }

local function add_words(scene, matrix)
  local follow_basis = m.TexText('Follow', 'our choice', '\\\\ of basis vectors', { arg_separator = ' ' })
  follow_basis:set_color_by_tex('our choice', m.YELLOW)
  follow_basis:add_background_rectangle()
  follow_basis:next_to(matrix, m.LEFT, m.MED_SMALL_BUFF)
  local record = m.TexText('Record using \\\\', 'our coordinates', { arg_separator = ' ' })
  record:set_color_by_tex('our coordinates', m.YELLOW)
  record:add_background_rectangle()
  record:next_to(matrix, m.DOWN, m.MED_SMALL_BUFF, m.LEFT)
  scene:play(m.Write(follow_basis))
  scene:wait()
  scene:play(m.Write(record))
  scene:wait()
end

return function(scene)
  scene:section('A 90 degree rotation', { source = 552 })
  scene:setup_linear_transformation()
  local words = m.TexText('$90^\\circ$ rotation')
  words:scale(1.2)
  words:add_background_rectangle()
  words:to_edge(m.UP)

  local matrix = m.Matrix({ { 0, -1 }, { 1, 0 } })
  matrix:set_column_colors(m.X_COLOR, m.Y_COLOR)
  matrix:add_background_rectangle()
  matrix:next_to(words, m.DOWN)
  matrix:shift(m.RIGHT * 2)

  scene:play(m.Write(words))
  scene:add_foreground_mobject(words)
  scene:wait()
  scene:apply_transposed_matrix(T_MATRIX)
  scene:wait()
  scene:section('Follow i-hat and j-hat', { source = 561 })
  scene:play(m.Rotate(scene.i_hat, math.pi / 12, { about_point = m.ORIGIN }),
    m.Rotate(scene.j_hat, -math.pi / 12, { about_point = m.ORIGIN }), { rate_func = m.wiggle, run_time = 2 })
  scene:wait()

  local coord_arrays = { m.Matrix(T_MATRIX[1]), m.Matrix(T_MATRIX[2]) }
  for i, vect in ipairs({ scene.i_hat, scene.j_hat }) do
    local coords = coord_arrays[i]
    coords:scale(0.7)
    coords:add_background_rectangle()
    coords:set_color(vect:get_color())
    coords:next_to(vect:get_end(), i == 2 and m.UP or m.RIGHT, m.MED_SMALL_BUFF)
    scene:play(m.Write(coords))
    scene:wait()
  end
  local i_coords, j_coords = coord_arrays[1], coord_arrays[2]
  local mm = matrix:get_mob_matrix()
  scene:section('The columns of our matrix', { source = 572 })
  scene:play(m.Transform(i_coords.background_rectangle, matrix.background_rectangle),
    m.Transform(i_coords:get_brackets(), matrix:get_brackets()),
    m.Transform(i_coords:get_entries(), m.VGroup(mm[1][1], mm[2][1])))
  scene:play(m.FadeOut(j_coords.background_rectangle), m.FadeOut(j_coords:get_brackets()),
    m.Transform(j_coords:get_entries(), m.VGroup(mm[1][2], mm[2][2])))
  scene:wait()
  scene:section('Tied to our choice of basis', { source = 576 })
  add_words(scene, matrix)
end
