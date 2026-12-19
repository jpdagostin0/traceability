-- RotateSpaceAboutYAxis: all of space turns 90 degrees about the y axis.
-- (An empty class in footnote.py: the 2016 3D footage.)
--
-- Adapted from 3Blue1Brown's "Three-dimensional linear transformations"
-- (_2016/eola/footnote.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local S = require 'parts.space'

return function(scene)
  scene:section('Rotate about the y axis', { source = 137 })
  scene:clear()
  S.three_d_camera(scene, { zoom = 0.9 })
  local axes = S.axes()
  local lattice = S.lattice({ opacity = 0.45 })
  local basis = S.basis()
  scene:add(axes, lattice, basis)
  scene:wait()
  -- Turning about the y axis, so space turns like a wheel on that axle.
  local anims = {}
  for _, mob in ipairs({ lattice, basis }) do
    anims[#anims + 1] = m.Rotate(mob, math.pi / 2, { axis = m.UP, about_point = m.ORIGIN })
  end
  anims[#anims + 1] = { run_time = 4 }
  scene:play(unpack(anims))
  scene:wait(2)
end
