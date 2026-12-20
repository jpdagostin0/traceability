-- WorkOutInverseComputation: the inverse matrix times our (3, 2) is her
-- (5/3, 1/3).
--
-- Adapted from 3Blue1Brown's "Change of basis" (_2016/eola/chapter9.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
return function(scene)
  scene:section('(3, 2) in her language', { source = 491 })
  scene:clear()
  local our_vector = m.Matrix({ 3, 2 })
  local her_vector = m.Matrix({ '5/3', '1/3' })
  local matrix = m.Matrix({ { '1/3', '1/3' }, { '-1/3', '2/3' } }, { h_buff = 1.8 })
  our_vector:set_color(m.BLUE_D)
  her_vector:set_color(m.MAROON_B)
  local equals = m.Tex('=')
  local equation = m.VGroup(matrix, our_vector, equals, her_vector)
  for _, mob in ipairs({ matrix, our_vector, her_vector }) do mob:set_height(2) end
  equation:arrange(m.RIGHT)

  local matrix_brace = m.Brace(matrix, m.UP)
  local our_vector_brace = m.Brace(our_vector)
  local her_vector_brace = m.Brace(her_vector, m.UP)
  local matrix_text = m.TexText('Inverse \\\\ change of basis \\\\ matrix')
  matrix_text:next_to(matrix_brace, m.UP, m.SMALL_BUFF)
  local our_text = m.TexText('Written in \\\\ our language')
  our_text:set_color(m.BLUE_D)
  local her_text = m.TexText('Same vector \\\\ in her language')
  her_text:set_color(m.MAROON_B)
  for _, text in ipairs({ our_text, her_text }) do text:scale(0.7) end
  our_text:next_to(our_vector_brace, m.DOWN, m.SMALL_BUFF)
  her_text:next_to(her_vector_brace, m.UP, m.SMALL_BUFF)

  scene:add(our_vector)
  scene:play(m.GrowFromCenter(our_vector_brace), m.Write(our_text))
  scene:wait()
  scene:play(m.FadeIn(matrix), m.GrowFromCenter(matrix_brace), m.Write(matrix_text))
  scene:wait()
  scene:play(m.Write(equals), m.Write(her_vector))
  scene:play(m.GrowFromCenter(her_vector_brace), m.Write(her_text))
  scene:wait()
end
