-- EigenvectorToAxisOfRotation: the eigenvector is the axis of rotation.
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Eigenvector: axis of rotation', { source = 256 })
  local view = scene.rotation_view
  local words = { C.boxed(m.TexText('Eigenvector')), C.boxed(m.TexText('Axis of rotation')) }
  for _, w in ipairs(words) do w:scale(1.4):to_edge(m.UP) end
  scene:play(m.Write(words[1]), view.orbit(1))
  scene:play(view.orbit(1))
  scene:play(m.Transform(words[1], words[2]), view.orbit(1))
  scene:play(m.ChangeValue(view.turn, 2 * math.pi, { run_time = 3 }), view.orbit(3))
end
