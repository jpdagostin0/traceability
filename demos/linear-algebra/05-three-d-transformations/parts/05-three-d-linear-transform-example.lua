-- ThreeDLinearTransformExample: all of space, as a grid, smooshed by a
-- linear transformation that keeps grid lines parallel and evenly spaced and
-- the origin fixed. (An empty class in footnote.py: the 2016 3D footage.)
--
-- Adapted from 3Blue1Brown's "Three-dimensional linear transformations"
-- (_2016/eola/footnote.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local S = require 'parts.space'

return function(scene)
  scene:section('Transforming space', { source = 60 })
  scene:clear()
  S.three_d_camera(scene)
  local axes = S.axes()
  local lattice = S.lattice()
  scene:add(axes)
  scene:begin_ambient_camera_rotation(0.06)
  scene:play(m.Create(lattice, { run_time = 3, lag_ratio = 0.02 }))
  scene:wait()
  S.apply(scene, S.EXAMPLE, { lattice }, { run_time = 4 })
  scene:wait(2)
  S.apply(scene, S.ROTATE_Y, { lattice }, { run_time = 3 })
  scene:wait(1)
  scene:stop_ambient_camera_rotation()
end
