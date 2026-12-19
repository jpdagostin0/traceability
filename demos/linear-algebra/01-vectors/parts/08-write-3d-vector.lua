-- Write3DVector: the triplet (2, 1, 3), each coordinate written as the
-- matching step is walked in the 3D picture beside it.
--
-- Adapted from 3Blue1Brown's "Vectors" (_2016/eola/chapter1.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local T = require 'parts.three-d'

return function(scene)
  scene:section('Triplets of numbers', { source = 252 })
  local array = m.Matrix({ '2', '1', '3' }):scale(1.5)
  array:move_to(m.RIGHT * 4.5)
  local entries = array:get_mob_matrix()
  local x, y, z = entries[1][1], entries[2][1], entries[3][1]
  local brackets = array:get_brackets()
  x:set_color(m.X_COLOR)
  y:set_color(m.Y_COLOR)
  z:set_color(m.Z_COLOR)

  scene:add(brackets)
  scene:play(m.GrowArrow(T.vector))
  for i, step in ipairs({ { x, 256, 'along x' }, { y, 259, 'parallel to y' }, { z, 263, 'parallel to z' } }) do
    scene:section('Move ' .. step[3], { source = step[2] })
    scene:play(m.Write(step[1]), m.ShowCreation(T.steps[i]), { run_time = 2 })
  end
  scene:wait()
  scene:section('One triplet, one vector', { source = 268 })
  scene:play(m.Indicate(T.vector))
  scene:play(m.Indicate(array))
  scene:wait()
end
