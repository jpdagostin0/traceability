-- TwoLevels: using the transform to solve equations, versus seeing what it
-- is doing.
--
-- Adapted from 3Blue1Brown's "But what is a Laplace Transform?" (_2025/laplace/main_supplements.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local L = require 'parts.laplace'

return function(scene)
  scene:section('Two levels', { source = 18 })
  scene:clear()
  L.flat(scene)
  local words = m.VGroup(m.Text('Solve equations'), m.Text('See what it is doing'))
  words:scale(1.5)
  for i, y in ipairs({ 2, -2 }) do
    words[i]:set_y(y)
    words[i]:to_edge(m.LEFT, m.LARGE_BUFF)
    scene:play(m.Write(words[i]))
    scene:wait(2)
  end
end
