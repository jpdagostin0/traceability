-- TransformOnlyBasisVectors, first half: as in two dimensions, the
-- transformation is fixed by where the basis vectors go; now there are three
-- of them. (An empty class in footnote.py: the 2016 3D footage.)
--
-- Adapted from 3Blue1Brown's "Three-dimensional linear transformations"
-- (_2016/eola/footnote.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local S = require 'parts.space'

return function(scene)
  scene:section('Three basis vectors', { source = 87 })
  scene:clear()
  S.three_d_camera(scene, { zoom = 1.1 })
  local axes = S.axes()
  local lattice = S.lattice({ opacity = 0.35 })
  local basis = S.basis()
  scene:add(axes, lattice)
  scene:begin_ambient_camera_rotation(0.05)
  scene:wait()
  scene:play(m.GrowArrow(basis[1]), m.GrowArrow(basis[2]), m.GrowArrow(basis[3]), { run_time = 2 })
  scene:play(m.Write(S.basis_labels()))
  scene:wait(4)
  scene:stop_ambient_camera_rotation()
end
