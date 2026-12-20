-- InputParallelepipedTopViewToSideView: from above the base is the unit
-- square; from the side the height is z.
--
-- Adapted from 3Blue1Brown's "Cramer's rule, explained geometrically"
-- (_2018/cramer.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene, ctx)
  scene:section('Top view, side view', { source = 435 })
  local view = ctx.view
  scene:play(view:set(view.phi, 0), view:set(view.theta, -90 * m.DEGREES), { run_time = 2.5 })
  scene:wait(1)
  scene:play(view:set(view.phi, 88 * m.DEGREES), { run_time = 3 })
  scene:wait(1.5)
  scene:play(view:set(view.phi, 70 * m.DEGREES), view:set(view.theta, -60 * m.DEGREES), { run_time = 2 })
end
