-- ThreeDShowRotationWithEigenvector: the vector along the axis stays on its span (an empty class in the source; the video's 3D render, drawn as a projected 3D view).
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('An eigenvector of the rotation', { source = 251 })
  local R = require 'parts.rotation'
  local view = scene.rotation_view
  -- EigenvectorToAxisOfRotation's words, composited beside the arrow's tip in the video.
  local tip = R.axis_tip()
  local words = { m.TexText('Eigenvector'), m.TexText('Axis of rotation') }
  words[1]:set_width(3.6)
  words[2]:set_width(4.85)
  for _, w in ipairs(words) do w:next_to(tip, m.RIGHT, 1):shift(m.UP * 0.1) end
  scene.rotation_words = words
  scene:play(m.ChangeValue(view.axis_on, 1, { run_time = 1.5 }))
  scene:play(m.Write(words[1]), m.ChangeValue(view.turn, 4 * math.pi, { run_time = 3 }))
end
