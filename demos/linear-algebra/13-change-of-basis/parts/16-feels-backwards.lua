-- FeelsBackwards: the matrix takes our grid to hers but her language to
-- ours; its inverse goes the other way.
--
-- Adapted from 3Blue1Brown's "Change of basis" (_2016/eola/chapter9.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local J = require 'parts.jennifer'

return function(scene)
  scene:section('It feels backwards', { source = 404 })
  scene:clear()
  local matrix = m.Matrix(J.COB)
  matrix:set_column_colors(m.X_COLOR, m.Y_COLOR)
  matrix:shift(m.UP)
  local top_arrow = m.Arrow(matrix:get_left(), matrix:get_right(), { buff = 0 })
  local bottom_arrow = top_arrow:copy():rotate(math.pi)
  top_arrow:next_to(matrix, m.UP, m.LARGE_BUFF)
  bottom_arrow:next_to(matrix, m.DOWN, m.LARGE_BUFF)
  top_arrow:set_color(m.BLUE)

  local jenny_grid = m.TexText("Jennifer's grid"):set_color(m.BLUE)
  local our_grid = m.TexText('Our grid'):set_color(m.BLUE)
  local jenny_language = m.TexText("Jennifer's language")
  local our_language = m.TexText('Our language')
  our_grid:next_to(top_arrow, m.LEFT)
  jenny_grid:next_to(top_arrow, m.RIGHT)
  jenny_language:next_to(bottom_arrow, m.RIGHT)
  our_language:next_to(bottom_arrow, m.LEFT)

  scene:add(matrix)
  scene:play(m.Write(our_grid))
  scene:play(m.ShowCreation(top_arrow), m.Write(jenny_grid))
  scene:wait(2.5)
  scene:section('Our grid to hers', { source = 407.8 })
  scene:section('Her language to ours', { source = 410 })
  scene:play(m.Write(jenny_language))
  scene:play(m.ShowCreation(bottom_arrow), m.Write(our_language))
  scene:wait()

  -- Swap things
  scene:section('The inverse swaps them', { source = 429 })
  local inverse_word = m.TexText('Inverse')
  inverse_word:next_to(matrix, m.LEFT, m.MED_SMALL_BUFF)
  local inverse_exponent = m.Tex('-1')
  inverse_exponent:next_to(matrix:get_corner(m.UR), m.RIGHT)
  scene:play(m.Write(inverse_word), m.Write(inverse_exponent))
  local s1, s2 = J.swap(jenny_grid, our_grid, { path_arc = math.pi })
  scene:play(s1, s2, m.ApplyMethod(top_arrow, function(c)
    c:scale(0.8):shift(m.RIGHT * 0.8):set_color(m.BLUE)
  end))
  s1, s2 = J.swap(jenny_language, our_language, { path_arc = math.pi })
  scene:play(s1, s2, m.ApplyMethod(bottom_arrow, function(c) c:scale(0.8):shift(m.RIGHT * 0.8) end))
  scene:wait()
end
