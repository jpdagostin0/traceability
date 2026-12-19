-- PrepareForRank: new terminology: rank.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('New terminology', { source = 482 })
  scene:clear()
  local words = m.TexText('New terminology: ', 'rank', { arg_separator = ' ' })
  words[2]:set_color(m.TEAL)
  scene:play(m.Write(words))
  scene:wait()
end
