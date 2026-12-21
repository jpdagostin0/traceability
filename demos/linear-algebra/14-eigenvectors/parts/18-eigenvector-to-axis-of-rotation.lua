-- EigenvectorToAxisOfRotation: the eigenvector is the axis of rotation.
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Eigenvector: axis of rotation', { source = 256 })
  local view = scene.rotation_view
  local words = scene.rotation_words
  scene:wait(1.5)
  scene:play(m.Transform(words[1], words[2]))
  scene:play(m.ChangeValue(view.turn, 6 * math.pi, { run_time = 3 }))
end
