-- JacobianDeterminantAnimation: f(x, y) = (x + sin y, y + sin x) zoomed in
-- 20 times around (-2, 1). The outer yellow box is the zoomed camera's
-- frame, the inner one the unit square shrunk to one cell of the fine grid;
-- up close the warp looks linear and the square's area barely changes. The
-- video plays it, cuts back and plays it again (three times in all).
--
-- Adapted from 3Blue1Brown's (Grant Sanderson's) Khan Academy animations
-- (_2015/ka_playgrounds/jacobian_animations.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local B = require 'parts.board'
local Z = require 'parts.zoom'

return function(scene)
  local st = B.ctx.zoom
  scene:section('Zooming in around (-2, 1)', { source = 162 })

  scene:section('Locally linear', { source = 170 })
  B.till(scene, 171.5)
  Z.play(st)

  scene:section('The inner yellow box', { source = 179 })
  B.till(scene, 182.5)
  Z.rewind(st)

  scene:section('Areas barely change', { source = 195 })
  B.till(scene, 196.5)
  Z.play(st)
  B.till(scene, 203)
  Z.rewind(st)
end
