-- ThreeDShowRotation: the cube turns about an axis (an empty class in the source; the video's 3D render, drawn as a projected 3D view).
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('A rotation in space', { source = 247 })
  local view = scene.rotation_view
  scene:wait(0.9)
  scene:play(m.ChangeValue(view.turn, 2 * math.pi, { run_time = 3 }),
    m.FadeOut(scene.rotation_title, { run_time = 3 }))
end
