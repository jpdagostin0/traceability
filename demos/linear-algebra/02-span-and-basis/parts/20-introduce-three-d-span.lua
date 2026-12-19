-- IntroduceThreeDSpan (an empty class: 3D footage, rebuilt): the plane
-- tilts back and the third dimension appears.
--
-- Adapted from 3Blue1Brown's "Linear combinations, span, and basis vectors"
-- (_2016/eola/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local span3d = require 'parts.span3d'

return function(scene)
  scene:section('Into three dimensions', { source = 358 })
  scene:clear()
  scene:lock_in_faded_grid()
  scene:wait()
  local axes = m.ThreeDAxes({ x_range = { -5, 5, 1 }, y_range = { -5, 5, 1 }, z_range = { -3, 4, 1 } })
  axes:set_stroke(m.GREY_B, 2)
  scene:move_camera({ phi = span3d.CAMERA.phi, theta = span3d.CAMERA.theta, zoom = span3d.CAMERA.zoom,
    focus = span3d.CAMERA.focus, run_time = 3, added_anims = { m.ShowCreation(axes) } })
  scene:wait()
end
