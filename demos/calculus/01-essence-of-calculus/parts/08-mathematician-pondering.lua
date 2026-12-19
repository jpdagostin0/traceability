-- MathematicianPonderingAreaUnderDifferentCurves: a pi creature wondering
-- about the areas under other graphs.
--
-- Adapted from 3Blue1Brown's "The essence of calculus" (_2017/eoc/chapter1.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Areas under other graphs', { source = 583 })
  scene:clear()
  local pi_creature = m.Randolph({ color = m.BLUE_C }):to_edge(m.DOWN)
  scene:add(pi_creature)
  scene:play(pi_creature:animate():change_mode('raise_left_hand'):look(m.UL))
  scene:wait(4)
  scene:play(pi_creature:animate():change_mode('raise_right_hand'):look(m.UR))
  scene:wait(4)
  scene:play(pi_creature:animate():change_mode('pondering'):look(m.UL))
  scene:wait(2)
end
