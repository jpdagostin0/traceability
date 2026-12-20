-- ThreeSpinExamples: three spinning spheres, about x, y and z.
--
-- Adapted from 3Blue1Brown's "A quick trick for computing eigenvalues"
-- (_2021/quick_eigen.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'Spins about x, y and z', 476)
  scene:set_camera_orientation({ phi = 70 * m.DEGREES, theta = (-20 - 90) * m.DEGREES, zoom = 0.9,
    focus = { 0, 0, 0 } })
  local anims = {}
  for i, vect in ipairs({ m.RIGHT, m.UP, m.OUT }) do
    local center = m.vec(0, 0, (2 - i) * 2.8)
    local axes = m.VGroup()
    for _, e in ipairs({ m.vec(1, 0, 0), m.vec(0, 1, 0), m.vec(0, 0, 1) }) do
      axes:add(m.Line(center - e, center + e, { color = m.WHITE, stroke_width = 3 }))
    end
    local mesh = C.sphere_mesh(0.45, vect, C.PAULI_COLORS[i], 12, 6)
    mesh:shift(center)
    local ball = m.Sphere({ radius = 0.44, color = m.GREY_D, opacity = 1, center = center, resolution = { 24, 12 } })
    scene:add(axes, ball, mesh)
    anims[#anims + 1] = m.Rotate(mesh, 4.5, { axis = vect, about_point = center, run_time = 4.5, rate_func = m.linear })
  end
  scene:play(unpack(anims))
end
