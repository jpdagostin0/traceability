-- OpeningQuote: Emil Artin on throwing the matrices out.
--
-- Adapted from 3Blue1Brown's "Matrix multiplication as composition"
-- (_2016/eola/chapter4.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Opening quote', { source = 0 })
  scene:clear()
  -- OldTexText joined its strings with spaces; the line break is the video's.
  local words = m.TexText('It is my experience that proofs involving', 'matrices',
    '\\\\ can be shortened by 50% if one', 'throws the matrices out.', { arg_separator = ' ' })
  words:set_width(m.FRAME_WIDTH - 2)
  words:to_edge(m.UP)
  words[2]:set_color(m.GREEN)
  words[4]:set_color(m.BLUE)
  local author = m.TexText('-Emil Artin', { color = m.YELLOW })
  author:next_to(words, m.DOWN, 0.5)
  scene:play(m.FadeIn(words))
  scene:wait(2)
  scene:play(m.Write(author, { run_time = 3 }))
  scene:wait()
end
