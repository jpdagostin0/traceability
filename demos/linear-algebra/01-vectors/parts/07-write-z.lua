-- WriteZ: a big "z" for the third axis, which grows perpendicular to the
-- other two in the 3D picture beside it.
--
-- Adapted from 3Blue1Brown's "Vectors" (_2016/eola/chapter1.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local T = require 'parts.three-d'

return function(scene)
  scene:section('The z-axis', { source = 246 })
  -- WriteZ's big z is laid over the render at the top of the z axis in
  -- the video, the size of a label.
  scene:play(m.Write(T.z_label, { run_time = 2 }), m.ShowCreation(T.z_axis, { run_time = 2 }))
  scene:wait(4)
end
