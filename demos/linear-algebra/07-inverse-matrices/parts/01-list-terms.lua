-- ListTerms: the four ideas of the video, written one by one.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Under the light of linear transformations', { source = 10 })
  scene:clear()
  local title = m.TexText('Under the light of linear transformations')
  title:set_color(m.YELLOW)
  title:to_edge(m.UP)
  local randy = m.Randolph():to_corner(m.DL)
  local words = m.VGroup()
  for _, s in ipairs({ 'Inverse matrices', 'Column space', 'Rank', 'Null space' }) do
    words:add(m.TexText(s))
  end
  words:arrange(m.DOWN, nil, { aligned_edge = m.LEFT })
  words:next_to(title, m.DOWN, nil, m.LEFT)
  words:shift(m.RIGHT)

  scene:add(title, randy)
  for i = 1, words:len() do
    scene:play(m.Write(words[i]), { run_time = 1 })
    if i % 2 == 1 then scene:play(m.Blink(randy)) else scene:wait() end
  end
  scene:wait()
end
