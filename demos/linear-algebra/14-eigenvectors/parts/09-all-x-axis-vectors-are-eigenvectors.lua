-- AllXAxisVectorsAreEigenvectors: every vector on the x-axis is stretched by 3.
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('The whole x-axis', { source = 146 })
  C.example_scene(scene)
  local xs = C.range(math.floor(m.FRAME_X_RADIUS), 1, -1)
  local vectors = C.fan(scene, { 1, 0 }, xs, m.YELLOW, m.X_COLOR)
  scene:remove(vectors)
  scene:play(m.Create(vectors))
  scene:wait()
  scene:apply_transposed_matrix(scene.t_matrix, { path_arc = 0 })
  scene:wait()
end
