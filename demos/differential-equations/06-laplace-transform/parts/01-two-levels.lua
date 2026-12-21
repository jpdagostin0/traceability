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
  -- On a grey card beside screens of the transform at work (editing).
  local bg = m.FullScreenRectangle():set_fill(m.GREY_E, 1):set_stroke(nil, 0):scale(3):shift(m.IN * 0.05)
  local screens = require('parts.opening').side_screens()
  scene:add(bg, screens)
  local words = m.VGroup(m.Text('Solve equations'), m.Text("See what it's doing"))
  for i, y in ipairs({ 2, -1.3 }) do
    words[i]:set_y(y)
    words[i]:to_edge(m.LEFT, 0.8)
    scene:play(m.Write(words[i]))
    scene:wait(2)
  end
end
