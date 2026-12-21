-- ThirdVectorOnSpanOfFirstTwo (an empty class: 3D footage, rebuilt): u lies
-- on the sheet of v and w, and scaling it never leaves the sheet.
--
-- Adapted from 3Blue1Brown's "Linear combinations, span, and basis vectors"
-- (_2016/eola/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local span3d = require 'parts.span3d'

return function(scene)
  scene:section('u on the sheet', { source = 448 })
  -- v, w and u are already up (grown in the previous part); the camera
  -- starts turning while they stand.
  local st = scene.span3d_state
  scene:begin_ambient_camera_rotation(0.1)
  scene:wait(3)
  span3d.start_combination(st)
  for _, s in ipairs({ { 0.5, 0.8, 1.8 }, { 0.5, 0.8, -1.5 }, { -0.6, 0.4, 0.8 }, { 1, -0.5, 2 } }) do
    span3d.move(st, s, { trail = true })
  end
  scene:wait(1)
  scene:stop_ambient_camera_rotation()
end
