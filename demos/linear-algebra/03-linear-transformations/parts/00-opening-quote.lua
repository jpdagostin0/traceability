-- OpeningQuote: Morpheus on the Matrix.
--
-- Adapted from 3Blue1Brown's "Linear transformations and matrices"
-- (_2016/eola/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
return function(scene)
  scene:section('Opening quote', { source = 0 })
  scene:clear()
  -- 2016 TexText wrapped at LaTeX's text width (the break falls after
  -- "You", as the video shows), so set_width scaled two lines, not one long
  -- line.
  local words = m.TexText('Unfortunately, no one can be told what the', 'Matrix', 'is. You \\\\ have to',
    'see it for yourself.', { arg_separator = ' ' })
  words:set_width(m.FRAME_WIDTH - 2)
  words:to_edge(m.UP)
  words[2]:set_color(m.GREEN)
  words[4]:set_color(m.BLUE)
  local author = m.TexText('-Morpheus', { color = m.YELLOW })
  author:next_to(words, m.DOWN, 0.5)
  local comment = m.TexText('(Surprisingly apt words on the importance of \\\\ understanding matrix operations visually.)')
  comment:next_to(author, m.DOWN, 1)

  scene:play(m.FadeIn(words))
  scene:wait(3)
  scene:play(m.Write(author, { run_time = 3 }))
  scene:wait()
  scene:play(m.Write(comment))
  scene:wait()
end
