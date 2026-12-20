-- OpeningQuote: Poincare on giving the same name to different things.
--
-- Adapted from 3Blue1Brown's "Change of basis" (_2016/eola/chapter9.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
return function(scene)
  scene:section('Opening quote', { source = 0 })
  scene:clear()
  local words = m.TexText('“Mathematics is the art of giving the \\\\', 'same name', 'to', 'different things',
    '.”', { arg_separator = ' ' })
  words:set_color_by_tex('same name', m.BLUE)
  words:set_color_by_tex('different things', m.MAROON_B)
  if words:get_width() > m.FRAME_WIDTH - 1 then words:set_width(m.FRAME_WIDTH - 1) end
  words:to_edge(m.UP)
  local author = m.TexText('-Henri Poincar$\\acute{\\text{e}}$.')
  author:set_color(m.YELLOW)
  author:next_to(words, m.DOWN, 0.5)
  scene:play(m.FadeIn(words))
  scene:wait(2)
  scene:play(m.Write(author, { run_time = 3 }))
  scene:wait(2)
end
