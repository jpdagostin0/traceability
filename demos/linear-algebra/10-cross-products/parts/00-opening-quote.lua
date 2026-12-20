-- OpeningQuote: "Every dimension is special." (Jeff Lagarias)
--
-- Adapted from 3Blue1Brown's "Cross products" (_2016/eola/chapter8.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Opening quote', { source = 0 })
  scene:clear()
  C.flat(scene)
  local words = m.TexText('“Every dimension is special.”')
  words:to_edge(m.UP)
  local author = m.TexText('-Jeff Lagarias')
  author:set_color(m.YELLOW)
  author:next_to(words, m.DOWN, 0.5)
  scene:play(m.FadeIn(words))
  scene:wait(1)
  scene:play(m.Write(author, { run_time = 3 }))
  scene:wait()
end
