-- DefineSpan: the span of v and w is the set of all their linear
-- combinations, a v + b w with a and b varying over all real numbers.
--
-- Adapted from 3Blue1Brown's "Linear combinations, span, and basis vectors"
-- (_2016/eola/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Span', { source = 241 })
  scene:clear()
  local definition = m.TexText('The', ' “span”', ' of', ' $' .. C.v .. '$', ' and', ' $' .. C.w .. '$',
    ' is the \\\\ set of all their', ' linear combinations.')
  definition[2]:set_color(m.PINK)
  definition[4]:set_color(C.V_COLOR)
  definition[6]:set_color(C.W_COLOR)
  definition[8]:set_color(m.YELLOW)
  definition:set_width(m.FRAME_WIDTH - 1)
  definition:to_edge(m.UP)

  local equation = m.Tex('a', C.v, '+', 'b', C.w)
  equation[2]:set_color(C.V_COLOR)
  equation[5]:set_color(C.W_COLOR)
  equation:scale(2)
  equation:next_to(definition, m.DOWN, 1)

  local vary_words = m.TexText('Let $a$ and $b$ vary \\\\ over all real numbers')
  vary_words:scale(1.5)
  vary_words:next_to(equation, m.DOWN, 1.2)
  local arrows = C.arrows_to_letters(vary_words, equation, { 0.06, 0.62 })

  scene:play(m.Write(definition))
  scene:play(m.Write(equation))
  scene:wait()
  scene:play(m.FadeIn(vary_words), m.ShowCreation(arrows))
  scene:wait()
end
