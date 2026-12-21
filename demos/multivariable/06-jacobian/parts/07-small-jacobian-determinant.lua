-- SmallJacobianDeterminant: the zoomed animation around (0, 1), where the
-- Jacobian determinant is 0.46: the little square visibly contracts. The
-- video plays it once and holds the result to the end.
--
-- Adapted from 3Blue1Brown's (Grant Sanderson's) Khan Academy animations
-- (_2015/ka_playgrounds/jacobian_animations.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local B = require 'parts.board'
local Z = require 'parts.zoom'

return function(scene)
  scene:section('Zooming in around (0, 1)', { source = 487 })

  scene:section('Areas contract', { source = 491 })
  B.till(scene, 492)
  Z.play(B.ctx.small_zoom)
  scene:section('Squished by 0.46', { source = 498 })
end
