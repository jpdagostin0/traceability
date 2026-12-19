-- JacobianDeterminantAnimation: f(x, y) = (x + sin y, y + sin x) zoomed in
-- 20 times around (-2, 1). The outer yellow box is the zoomed camera's
-- frame, the inner one the unit square shrunk to one cell of the fine grid;
-- up close the warp looks linear and the square's area barely changes. The
-- video plays it, rewinds and plays it again.
--
-- Adapted from 3Blue1Brown's (Grant Sanderson's) Khan Academy animations
-- (_2015/ka_playgrounds/jacobian_animations.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local Z = require 'parts.zoom'

return function(scene)
  scene:section('Zooming in around (-2, 1)', { source = 162 })
  local st = Z.setup(scene, m.LEFT * 2 + m.UP)
  scene:wait()

  scene:section('Locally linear', { source = 170 })
  Z.play(st)
  scene:wait()

  scene:section('The inner yellow box', { source = 179 })
  Z.rewind(st)
  scene:play(m.Indicate(st.square, { scale_factor = 1.5 }))

  scene:section('Areas barely change', { source = 195 })
  Z.play(st)
  scene:wait(2)
  Z.finish(st)
end
