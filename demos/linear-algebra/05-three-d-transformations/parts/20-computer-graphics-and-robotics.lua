-- ComputerGraphicsAndRobotics: where 3D matrix multiplication matters.
--
-- Adapted from 3Blue1Brown's "Three-dimensional linear transformations"
-- (_2016/eola/footnote.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local S = require 'parts.space'

return function(scene)
  scene:section('Computer graphics and robotics', { source = 224 })
  scene:clear()
  S.flat_camera(scene)
  local mob = m.VGroup(m.TexText('Computer graphics'), m.TexText('Robotics'))
  mob:arrange(m.DOWN, 1)
  scene:play(m.Write(mob, { run_time = 1 }))
  scene:wait(2)
end
