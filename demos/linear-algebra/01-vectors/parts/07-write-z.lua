-- WriteZ: a big "z" for the third axis, which grows perpendicular to the
-- other two in the 3D picture beside it.
--
-- Adapted from 3Blue1Brown's "Vectors" (_2016/eola/chapter1.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local T = require 'parts.three-d'

return function(scene)
  scene:section('The z-axis', { source = 246 })
  local z = m.Tex('z', { color = m.Z_COLOR })
  z:set_height(4)
  z:move_to(m.RIGHT * 4)
  scene:play(m.Write(z, { run_time = 2 }), m.ShowCreation(T.z_axis, { run_time = 2 }))
  scene:play(m.Write(T.z_label))
  scene:wait(2)
  scene:play(m.FadeOut(z))
end
