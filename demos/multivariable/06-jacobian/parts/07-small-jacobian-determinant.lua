-- SmallJacobianDeterminant: the same zoomed animation around (0, 1), where
-- the Jacobian determinant is 0.46: the little square visibly contracts.
--
-- Adapted from 3Blue1Brown's (Grant Sanderson's) Khan Academy animations
-- (_2015/ka_playgrounds/jacobian_animations.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local Z = require 'parts.zoom'

return function(scene)
  scene:section('Zooming in around (0, 1)', { source = 487 })
  local st = Z.setup(scene, m.UP)
  scene:wait(1)

  scene:section('Areas contract', { source = 491 })
  Z.play(st)
  scene:wait(3)
  scene:section('Squished by 0.46', { source = 498 })
  Z.rewind(st)
  Z.play(st)
  scene:wait(1)
  Z.finish(st)
end
