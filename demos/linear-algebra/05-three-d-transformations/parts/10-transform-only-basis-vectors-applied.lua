-- TransformOnlyBasisVectors, second half: only the basis vectors move,
-- with a copy of the original axes left behind, so we can read off the
-- coordinates where each lands. (An empty class in footnote.py: the 2016 3D
-- footage.)
--
-- Adapted from 3Blue1Brown's "Three-dimensional linear transformations"
-- (_2016/eola/footnote.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local S = require 'parts.space'

return function(scene, ctx)
  scene:section('Follow only the basis vectors', { source = 107 })
  scene:clear()
  S.three_d_camera(scene, { zoom = 1.3 })
  local axes = S.axes()
  local lattice = S.lattice({ opacity = 0.35 })
  local basis = S.basis()
  scene:add(axes, lattice, basis)
  scene:wait()
  -- The full grid gets messy: follow i-hat, j-hat and k-hat only.
  scene:play(m.FadeOut(lattice), { run_time = 2 })
  scene:wait(2)

  scene:section('Where each lands', { source = 116 })
  scene:move_camera({ zoom = 1.8, run_time = 1 })
  scene:begin_ambient_camera_rotation(0.05)
  S.apply(scene, S.EXAMPLE, { basis }, { run_time = 3 })
  local labels = S.basis_labels({ S.column(S.EXAMPLE, 1), S.column(S.EXAMPLE, 2), S.column(S.EXAMPLE, 3) })
  scene:play(m.FadeIn(labels))
  -- The tips' coordinates, read against the axes left in the background.
  local dots = m.VGroup()
  for k = 1, 3 do
    dots:add(m.Dot(S.column(S.EXAMPLE, k), { color = ({ S.X_COLOR, S.Y_COLOR, S.Z_COLOR })[k], radius = 0.08 }))
  end
  scene:play(m.FadeIn(dots))
  scene:wait(2)
  scene:stop_ambient_camera_rotation()
  -- PutTogether3x3Matrix writes over this picture.
  ctx.basis = basis
end
