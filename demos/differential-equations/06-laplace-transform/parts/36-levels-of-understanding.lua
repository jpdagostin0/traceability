-- LevelsOfUnderstanding: use, dissect, reinvent; the last chapter will
-- rebuild the transform from scratch.
--
-- Adapted from 3Blue1Brown's "But what is a Laplace Transform?" (_2025/laplace/main_supplements.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local L = require 'parts.laplace'

return function(scene)
  scene:section('Three levels', { source = 2032 })
  scene:clear()
  L.flat(scene)
  local car = m.Car():scale(0.8):to_corner(m.DR, 0.8)
  local items = m.VGroup(m.Text('1) Use', { font_size = 72 }), m.Text('2) Dissect', { font_size = 72 }),
    m.Text('3) Reinvent', { font_size = 72 }))
  items:arrange(m.DOWN, 1.0, { aligned_edge = m.LEFT })
  items:to_edge(m.LEFT, m.LARGE_BUFF)
  scene:play(m.FadeIn(car))
  for i = 1, 3 do
    scene:play(m.Write(items[i]))
    scene:wait(i == 3 and 2 or 1.5)
  end
  scene:section('Reinventing it', { source = 2043 })
  scene:play(m.Indicate(items[3]))
  scene:wait(8)
  scene:section('See you there', { source = 2059.58 })
  scene:wait(2)
end
