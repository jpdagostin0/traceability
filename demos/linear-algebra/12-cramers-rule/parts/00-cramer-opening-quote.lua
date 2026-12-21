-- The opening quote. cramer.py has two: CramerOpeningQuote (Picasso) and
-- AltOpeningQuote, the Jerry and Kramer exchange the video opens with
-- (after its logo), ported here.
--
-- Adapted from 3Blue1Brown's "Cramer's rule, explained geometrically"
-- (_2018/cramer.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

-- One speaker's line: the coloured name, then the text lines aligned
-- left beside it.
local function line(name, color, ...)
  local who = m.TexText(name .. ':')
  who:set_color(color)
  local words = m.VGroup()
  for _, s in ipairs({ ... }) do words:add(m.TexText(s)) end
  words:arrange(m.DOWN, 0.15, { aligned_edge = m.LEFT })
  words:next_to(who, m.RIGHT, 0.2)
  words:align_to(who, m.UP)
  return m.VGroup(who, words)
end

return function(scene)
  scene:section('Opening quote', { source = 0 })
  scene:clear()
  -- The video's logo animation plays first.
  scene:wait(3)
  local parts = m.VGroup(
    line('Jerry', m.YELLOW, "Ah, you're crazy!"),
    line('Kramer', m.BLUE, 'Am I? Or am I so sane that', 'you just blew your mind?'),
    line('Jerry', m.YELLOW, "It's impossible!"),
    line('Kramer', m.BLUE, 'Is it?! Or is it so possible', 'your head is spinning like a top?'))
  parts:arrange(m.DOWN, m.MED_LARGE_BUFF, { aligned_edge = m.LEFT })
  parts:move_to(m.ORIGIN)
  scene:add(parts[1])
  scene:play(m.FadeIn(parts[2], { lag_ratio = 0.1, run_time = 2 }))
  scene:play(m.FadeIn(parts[3], { lag_ratio = 0 }))
  scene:play(m.FadeIn(parts[4], { lag_ratio = 0.1, run_time = 2 }))
  -- Holds until 12 s, where the scene's narration expects the next part.
  scene:wait(4)
end
