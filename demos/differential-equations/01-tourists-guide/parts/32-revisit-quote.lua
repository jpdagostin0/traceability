-- RevisitQuote (wordy_scenes.py): Strogatz's quote again, and the
-- language of differential equations left on its own.
--
-- Adapted from 3Blue1Brown's "Differential equations, a tourist's guide"
-- (_2019/diffyq/part1/ of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Back to the quote', { source = 1588 })
  C.reset(scene)
  local opts = { arg_separator = ' ' }
  local line1 = m.TexText('“Since Newton, mankind has come to realize', opts)
  local line2 = m.TexText('that the', 'laws of physics', 'are always expressed', opts)
  local line3 = m.TexText('in the', 'language of differential equations', '.”', opts)
  local lines = m.VGroup(line1, line2, line3):arrange(m.DOWN, 0.25)
  lines:set_width(12):to_edge(m.UP)
  local author = m.TexText('-Steven Strogatz'):scale(1.2)
  author:next_to(lines, m.DOWN, m.MED_LARGE_BUFF):align_to(lines, m.RIGHT):shift(m.RIGHT + 0.5 * m.DOWN)
  line2[2]:set_color(m.YELLOW)
  line3[2]:set_color(m.BLUE)
  local quote = m.VGroup(lines, author)
  quote:scale(0.8, { about_edge = m.UL })
  local randy = m.Randolph({ color = m.BLUE_C }):to_corner(m.DL)
  scene:add(randy)
  scene:play(m.FadeIn(lines, { shift = m.DOWN }), m.FadeIn(author, { shift = m.LEFT }),
    randy:animate():change('raise_right_hand', quote))
  scene:play(m.Blink(randy))
  scene:wait(6)
  scene:play(randy:animate():change('angry', quote))
  scene:wait(6)
  scene:play(m.Blink(randy), m.FadeOut(randy, { run_time = 3 }))
  local new_part = m.TexText('Language of differential equations'):scale(1.4):set_color(m.BLUE):to_edge(m.UP)
  scene:play(m.ReplacementTransform(line3[2], new_part), m.FadeOut(line1), m.FadeOut(line2), m.FadeOut(line3[1]),
    m.FadeOut(line3[3]), m.FadeOut(author), { run_time = 2 })
  scene:wait(8)
end
