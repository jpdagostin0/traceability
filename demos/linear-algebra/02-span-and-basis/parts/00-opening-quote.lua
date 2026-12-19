-- OpeningQuote: Angus K. Rodgers on imaginative freedom.
--
-- Adapted from 3Blue1Brown's "Linear combinations, span, and basis vectors"
-- (_2016/eola/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Opening quote', { source = 0 })
  scene:clear()
  local words = m.TexText('Mathematics requires a small dose, not of genius, \\\\ but of an',
    'imaginative freedom', 'which, in a larger \\\\ dose, would be insanity.', { arg_separator = ' ' })
  words:set_color_by_tex('imaginative freedom', m.GREEN)
  if words:get_width() > m.FRAME_WIDTH - 1 then words:set_width(m.FRAME_WIDTH - 1) end
  words:to_edge(m.UP)
  local author = m.TexText('-Angus K. Rodgers', { color = m.YELLOW })
  author:next_to(words, m.DOWN, 0.5)
  scene:play(m.FadeIn(words))
  scene:wait(3)
  scene:play(m.Write(author, { run_time = 3 }))
  scene:wait()
end
