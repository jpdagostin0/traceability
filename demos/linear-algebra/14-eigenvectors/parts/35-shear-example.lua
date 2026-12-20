-- ShearExample: a shear's only eigenvectors are on the x-axis; det(A - lambda I) = (1 - lambda)^2 has the single root 1.
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('A shear', { source = 695 })
  C.example_scene(scene, { t_matrix = { { 1, 0 }, { 1, 1 } }, include_background_plane = false,
    foreground_plane_kwargs = { x_radius = m.FRAME_WIDTH, y_radius = m.FRAME_HEIGHT, secondary_line_ratio = 1 } })
  scene.plane:fade(0.5)
  C.introduce_matrix(scene)
  -- point_out_eigenvectors
  scene:section('Eigenvalue 1 along the x-axis', { source = 708 })
  local vectors = C.fan(scene, { 1, 0 }, C.range(math.floor(m.FRAME_X_RADIUS) + 1, 1, -1), m.YELLOW, m.X_COLOR)
  scene:remove(vectors)
  local words = m.VGroup(C.boxed(m.TexText('Eigenvectors')),
    C.boxed(C.row({ '\\text{with eigenvalue}', '1' }, { colors = { nil, C.LAMBDA } })))
  words:arrange(m.DOWN, m.MED_SMALL_BUFF)
  words:next_to(m.ORIGIN, m.DR, m.MED_SMALL_BUFF)
  scene:play(m.Create(vectors), { run_time = 2 })
  scene:play(m.Write(words))
  scene:wait()
  local lamb = m.Tex('\\lambda', { color = C.LAMBDA })
  lamb:next_to(scene.matrix, m.DOWN)
  scene:section('Its determinant', { source = 718 })
  scene:play(m.FadeIn(lamb))
  local anims, movers = C.lambda_to_diag(scene, lamb)
  scene:add(movers[2])
  scene:play(unpack(anims))
  scene:add_foreground_mobject(unpack(movers))
  scene:wait()
  C.show_determinant(scene, { shear = true, roots = { '\\lambda', '=1' }, root_colors = { C.LAMBDA } })
end
