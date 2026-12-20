-- SummarizeTranslationProcess: A (her basis in our coordinates) takes her
-- coordinates to ours; A inverse takes ours to hers.
--
-- Adapted from 3Blue1Brown's "Change of basis" (_2016/eola/chapter9.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local J = require 'parts.jennifer'

return function(scene)
  scene:section('Summary of translation', { source = 515 })
  scene:clear()
  -- define_matrix
  local matrix = m.Matrix({ { 2, -1 }, { 1, 1 } })
  matrix:set_column_colors(m.X_COLOR, m.Y_COLOR)
  local A, equals = m.Tex('A'), m.Tex('=')
  local equation = m.VGroup(A, equals, matrix)
  equation:arrange(m.RIGHT)
  equation:to_corner(m.UL)
  equation:shift(m.RIGHT)
  local words = m.TexText("Jennifer's basis vectors, \\\\ written in our coordinates")
  words:to_edge(m.LEFT)
  local mob_matrix = matrix:get_mob_matrix()
  local arrow1 = J.arrow(words, mob_matrix[2][1], { color = m.X_COLOR })
  local arrow2 = J.arrow(words, mob_matrix[2][2], { color = m.Y_COLOR })
  scene:add(A, equals, matrix)
  scene:play(m.Write(words), m.ShowCreation(arrow1), m.ShowCreation(arrow2))
  local A_copy = A:copy()

  -- show_translation
  local our_vector = m.Matrix({ 'x_o', 'y_o' })
  local her_vector = m.Matrix({ 'x_j', 'y_j' })
  our_vector:set_color(m.BLUE_D)
  her_vector:set_color(m.MAROON_B)
  A = m.Tex('A')
  local A_inv = m.Tex('A^{-1}')
  equals = m.Tex('=')
  equation = m.VGroup(A, her_vector, equals, our_vector)
  equation:arrange(m.RIGHT)
  equation:to_edge(m.RIGHT)
  equation:shift(m.UP * 0.5)
  A_inv:next_to(our_vector, m.LEFT)

  local her_words = m.TexText('Vector in her coordinates')
  her_words:set_color(m.MAROON_B)
  her_words:scale(0.8):to_corner(m.UR)
  local her_arrow = J.arrow(her_words, her_vector, { color = m.MAROON_B })
  local our_words = m.TexText('Same vector in\\\\ our coordinates')
  our_words:set_color(m.BLUE_D)
  our_words:scale(0.8):to_edge(m.RIGHT):shift(m.DOWN * 2)
  our_words:shift_onto_screen()
  local our_arrow = m.Arrow(our_words:get_top(), our_vector:get_bottom(), { color = m.BLUE_D })

  scene:play(m.Write(equation), m.Transform(A_copy, A))
  scene:remove(A_copy)
  scene:play(m.Write(her_words), m.ShowCreation(her_arrow))
  scene:play(m.Write(our_words), m.ShowCreation(our_arrow))
  scene:wait(2)
  scene:section('The inverse does the opposite', { source = 526 })
  local moved = m.VGroup(her_vector, equals)
  scene:play(m.ApplyMethod(moved, function(c) c:next_to(A_inv, m.LEFT) end),
    m.ApplyMethod(her_arrow, function(c)
      c:rotate(-math.pi / 6)
      c:shift(m.LEFT * m.MED_SMALL_BUFF)
    end),
    m.Transform(A, A_inv, { path_arc = math.pi }))
  scene:wait()
end
