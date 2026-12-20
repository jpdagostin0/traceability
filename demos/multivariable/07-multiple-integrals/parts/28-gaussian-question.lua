-- GaussianQuestion: where does this come from? (1850)
--
-- Adapted from 3Blue1Brown's "Why pi is in the normal distribution (beyond
-- integral tricks)" (_2023/gauss_int/supplements.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'Where does this come from?', 787)
  local curve = m.FunctionGraph(function(x) return math.exp(-x * x) end, { x_range = { -3, 3, 0.1 } })
  curve:set_width(6)
  curve:set_height(2, true)
  curve:to_edge(m.RIGHT):shift(m.UP)
  curve:set_stroke(m.BLUE, 3)
  local func = m.Tex('{1 \\over \\sqrt{2 \\pi} } e^{-x^2 / 2}', { font_size = 40 })
  func:move_to(curve:get_bottom())
  local question = m.VGroup(m.Text('Where does this'), m.Text('come from?')):arrange(m.DOWN, 0.15)
  question:next_to(func, m.DOWN, m.MED_LARGE_BUFF)
  local year = m.Text('(1850)', { font_size = 40, color = m.GREY_B })
  year:next_to(question, m.DOWN, m.MED_LARGE_BUFF)
  scene:play(m.Create(curve), m.FadeIn(func), m.Write(question))
  scene:play(m.FadeIn(year, { shift = m.DOWN }))
  scene:wait(2)
end
