-- GleickQuote (wordy_scenes.py): James Gleick calls phase space
-- "one of the most powerful inventions of modern science". The book cover
-- and portrait are titled cards.
--
-- Adapted from 3Blue1Brown's "Differential equations, a tourist's guide"
-- (_2019/diffyq/part1/ of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('One of the most powerful inventions', { source = 1163 })
  C.reset(scene)
  local quote = m.VGroup(m.TexText('“[Phase space is] one of the most'),
    m.TexText('powerful inventions', 'of modern science.”', { arg_separator = ' ' })):arrange(m.DOWN)
  quote:to_edge(m.UP)
  local book = m.ImageMobject('Chaos', { height = 4.6, caption = 'James Gleick, 1987', aspect = 0.66 })
  book:next_to(m.ORIGIN, m.LEFT):to_edge(m.DOWN)
  local gleick = m.ImageMobject('James Gleick', { height = 4.6, aspect = 0.8 })
  gleick:next_to(m.ORIGIN, m.RIGHT):to_edge(m.DOWN)
  scene:play(m.FadeIn(book, { shift = m.RIGHT }), m.FadeIn(gleick, { shift = m.LEFT }))
  scene:wait()
  scene:play(m.Write(quote))
  scene:play(m.Write(quote[2][1]:copy():set_color(m.BLUE), { run_time = 1 }))
  scene:wait(10)
end
