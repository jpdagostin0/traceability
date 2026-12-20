-- ReactionsToInitialHeatEquation (_2019/diffyq/part2/pi_scenes.py): a blue
-- pi creature, horrified, then pondering the equation.
--
-- Adapted from 3Blue1Brown's "But what is a partial differential
-- equation? | DE2" (github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'First reactions', 80)
  local randy = m.Randolph({ color = m.BLUE_C })
  randy:center()
  local point = randy:get_corner(m.UL) + m.vec(-1, 1, 0)
  randy:look_at(point)
  scene:add(randy)
  scene:play(randy:animate():change('horrified', point))
  scene:wait()
  scene:play(randy:animate():change('pondering', point))
  scene:wait()
end
