-- FullSneakyEigenspace: the whole diagonal line is stretched by 2.
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('The whole diagonal line', { source = 169 })
  C.example_scene(scene)
  scene.matrix:shift(m.RIGHT * (-2 * scene.matrix:get_center()[1]))
  local vectors = C.fan(scene, { -1, 1 }, C.range(4.5, 0.5, -0.5), m.MAROON_B, m.YELLOW)
  scene:remove(vectors)
  local words = C.boxed(m.TexText('Stretch by 2'))
  words:next_to(m.ORIGIN, m.DL, m.MED_SMALL_BUFF)
  words:shift(m.LEFT * m.MED_SMALL_BUFF)
  words:rotate(3 * math.pi / 4 - math.pi)
  local start = words:copy():scale(0.5):set_fill(nil, 0):set_stroke(nil, nil, 0)
  scene:play(m.Create(vectors))
  scene:wait()
  scene:apply_transposed_matrix(scene.t_matrix, { path_arc = 0, added_anims = { m.Transform(start, words) } })
  scene:wait()
end
