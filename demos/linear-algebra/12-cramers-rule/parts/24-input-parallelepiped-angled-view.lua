-- InputParallelepipedAngledView: the parallelepiped of i-hat, j-hat and the
-- input; on the unit square as its base, its volume is its height z.
--
-- Adapted from 3Blue1Brown's "Cramer's rule, explained geometrically"
-- (_2018/cramer.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local View = require 'parts.space'

return function(scene, ctx)
  scene:section('The input parallelepiped', { source = 424 })
  scene:clear()
  local view = View.new(scene, { center = { 0, -0.8, 0 }, scale = 1.4 })
  view:turn(2, view:set(view.pp[3], 1, { run_time = 2 }))
  view:turn(8)
  ctx.view = view
end
