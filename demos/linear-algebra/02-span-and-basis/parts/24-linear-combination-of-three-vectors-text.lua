-- LinearCombinationOfThreeVectorsText: a v + b w + c u, and for the span
-- let the constants vary.
--
-- Adapted from 3Blue1Brown's "Linear combinations, span, and basis vectors"
-- (_2016/eola/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local span3d = require 'parts.span3d'

--- The text of LinearCombinationOfThreeVectorsText, laid out full frame.
local function words()
  local text = m.TexText('Linear combination of', ' $' .. C.v .. '$,', ' $' .. C.w .. '$,', ' and',
    ' $' .. C.u .. '$:')
  text[1]:set_color(m.GREEN)
  text[2]:set_color(C.V_COLOR)
  text[3]:set_color(C.W_COLOR)
  text[5]:set_color(C.U_COLOR)
  text:set_width(m.FRAME_WIDTH - 1)
  text:to_edge(m.UP)

  local equation = m.Tex('a', C.v, '+', 'b', C.w, '+', 'c', C.u)
  equation[2]:set_color(C.V_COLOR)
  equation[5]:set_color(C.W_COLOR)
  equation[8]:set_color(C.U_COLOR)
  equation:scale(1.5)
  equation:next_to(text, m.DOWN, 1)

  local span_comment = m.TexText('For', ' span', ', let these constants vary')
  span_comment[2]:set_color(m.YELLOW)
  span_comment:scale(1.5)
  if span_comment:get_width() > m.FRAME_WIDTH - 1 then span_comment:set_width(m.FRAME_WIDTH - 1) end
  span_comment:next_to(equation, m.DOWN, 2)
  local arrows = C.arrows_to_letters(span_comment, equation, { 0.04, 0.40, 0.76 })
  return text, equation, span_comment, arrows
end

--- The video lays this scene at half size over the 3D footage: its first
--- two lines in the lower left quarter, then (in 25-varying-...) all of
--- it in the upper right quarter.
local function shrink_into(group, quarter)
  group:scale(0.5, { about_point = m.ORIGIN })
  group:shift(m.vec(quarter[1] * m.FRAME_WIDTH / 4, quarter[2] * m.FRAME_HEIGHT / 4, 0))
  return group:fix_in_frame()
end

return function(scene)
  scene:section('Three scalars', { source = 420 })
  -- LinearCombinationOfThreeVectors' footage goes on underneath.
  local st = span3d.setup(scene)
  span3d.place(st, span3d.V, C.V_COLOR)
  span3d.place(st, span3d.W, C.W_COLOR)
  span3d.place(st, span3d.U_OFF, C.U_COLOR)

  local text, equation = words()
  shrink_into(m.VGroup(text, equation), { -1, -1 })
  scene:play(m.Write(text))
  scene:play(m.Write(equation))
  scene:wait()

  local t2, e2, comment, arrows = words()
  arrows:set_stroke(nil, 3)
  scene.three_vector_words = shrink_into(m.VGroup(t2, e2, comment, arrows), { 1, 1 })
end
