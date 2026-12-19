-- OpeningQuote: Hermann Weyl on coordinates.
--
-- Adapted from 3Blue1Brown's "Vectors" (_2016/eola/chapter1.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Opening quote', { source = 0 })
  local words = m.TexText('“The introduction of numbers as \\\\', 'coordinates',
    'is an act of violence.”', { arg_separator = ' ' })
  words:set_color_by_tex('coordinates', m.GREEN)
  words:to_edge(m.UP)
  local author = m.TexText('-Hermann Weyl', { color = m.YELLOW })
  author:next_to(words, m.DOWN, 0.5)

  scene:play(m.FadeIn(words))
  scene:wait(1)
  scene:play(m.Write(author, { run_time = 4 }))
  scene:wait()
end
