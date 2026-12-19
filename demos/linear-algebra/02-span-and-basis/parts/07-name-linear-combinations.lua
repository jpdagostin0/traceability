-- NameLinearCombinations: "Linear combination" of v and w, a v + b w with
-- arrows from the word "Scalars" to a and b.
--
-- Adapted from 3Blue1Brown's "Linear combinations, span, and basis vectors"
-- (_2016/eola/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Linear combination', { source = 182 })
  scene:clear()
  local words = m.TexText('“Linear combination” of', ' $' .. C.v .. '$', ' and', ' $' .. C.w .. '$')
  words[2]:set_color(C.V_COLOR)
  words[4]:set_color(C.W_COLOR)
  words:set_width(m.FRAME_WIDTH - 1)
  words:to_edge(m.UP)

  local equation = m.Tex('a', C.v, '+', 'b', C.w)
  equation[2]:set_color(C.V_COLOR)
  equation[5]:set_color(C.W_COLOR)
  equation:scale(2)
  equation:next_to(words, m.DOWN, 1)

  local scalars_word = m.TexText('Scalars')
  scalars_word:scale(1.5)
  scalars_word:next_to(equation, m.DOWN, 2)
  local arrows = C.arrows_to_letters(scalars_word, equation, { 0.06, 0.62 })

  scene:add(equation)
  scene:play(m.Write(words))
  scene:play(m.ShowCreation(arrows), m.Write(scalars_word))
  scene:wait(2)
end
