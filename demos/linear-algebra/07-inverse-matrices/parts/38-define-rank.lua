-- DefineRank: rank: the number of dimensions in the output.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Rank is the dimension of the output', { source = 502 })
  scene:clear()
  local rank = m.TexText('“Rank”')
  rank:set_color(m.TEAL)
  local arrow = m.DoubleArrow(m.LEFT, m.RIGHT):set_color(m.YELLOW_C) -- 2016 default
  local dims = m.TexText('Number of\\\\', 'dimensions \\\\', 'in the output', { arg_separator = ' ' })
  dims[2]:set_color(m.TEAL)
  rank:next_to(arrow, m.LEFT)
  dims:next_to(arrow, m.RIGHT)
  scene:play(m.Write(rank))
  scene:play(m.ShowCreation(arrow), m.Write(dims))
  scene:wait()
end
