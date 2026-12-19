-- ScaleAndAddBeforeTransformation (with ShowVCoordinateMeaning over it):
-- the coordinates of v scale i-hat, j-hat and k-hat, and the scaled vectors
-- add tip to tail to give v. (The 3D class is empty in footnote.py: the 2016
-- 3D footage.)
--
-- Adapted from 3Blue1Brown's "Three-dimensional linear transformations"
-- (_2016/eola/footnote.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local S = require 'parts.space'
local V = require 'parts.v-coordinate-meaning'

-- v's coordinates.
local COORDS = { 1, 2, 1 }

return function(scene, ctx)
  scene:section('Scale and add', { source = 169 })
  scene:clear()
  S.three_d_camera(scene, { zoom = 1, theta = -125 * m.DEGREES })
  local axes = S.axes()
  local lattice = S.lattice({ opacity = 0.2 })
  local basis = S.basis()
  scene:add(axes, lattice, basis)
  local x, y, z = COORDS[1], COORDS[2], COORDS[3]
  local p1, p2, p3 = m.vec(x, 0, 0), m.vec(x, y, 0), m.vec(x, y, z)
  local chain = m.VGroup(
    m.Arrow3D(m.ORIGIN, p1, { color = m.X_COLOR }),
    m.Arrow3D(p1, p2, { color = m.Y_COLOR }),
    m.Arrow3D(p2, p3, { color = m.Z_COLOR }))
  local v = m.Arrow3D(m.ORIGIN, p3, { color = m.YELLOW })
  scene:play(m.GrowArrow(v))
  local hud = V.construct(scene, V.CONFIG)
  -- x i-hat, then y j-hat from its tip, then z k-hat.
  for k = 1, 3 do
    scene:play(m.TransformFromCopy(basis[k], chain[k]), { run_time = 1.5 })
  end
  scene:wait(2)
  ctx.scale_and_add = { axes = axes, lattice = lattice, basis = basis, chain = chain, v = v, hud = hud }
end
