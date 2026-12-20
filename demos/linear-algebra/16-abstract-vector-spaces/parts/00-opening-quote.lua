-- OpeningQuote: Arnold on unmotivated axioms.
--
-- Adapted from 3Blue1Brown's "Abstract vector spaces"
-- (_2016/eola/chapter11.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

local unpack = unpack or table.unpack

return function(scene)
  scene:section('Opening quote', { source = 0 })
  scene:clear()
  -- Line breaks where manim's TexText wrapped the quote.
  local words = C.text('“Such', 'axioms,', 'together with other unmotivated definitions, \\\\',
    'serve mathematicians mainly by making it', 'difficult for the uninitiated \\\\',
    'to master their subject, thereby elevating its authority.”')
  words[2]:set_color(m.BLUE)
  words[5]:set_color(m.RED)
  if words:get_width() > m.FRAME_WIDTH - 2 then words:set_width(m.FRAME_WIDTH - 2) end
  words:to_edge(m.UP)
  local author = m.TexText('-Vladmir Arnold', { color = m.YELLOW })
  author:next_to(words, m.DOWN, m.MED_LARGE_BUFF)

  scene:play(m.Write(words, { run_time = 8 }))
  scene:wait()
  scene:play(m.FadeIn(author))
  scene:wait(3)
end
