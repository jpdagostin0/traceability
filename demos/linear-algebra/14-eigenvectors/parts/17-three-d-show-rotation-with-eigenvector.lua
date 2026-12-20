-- ThreeDShowRotationWithEigenvector: the vector along the axis stays on its span (an empty class in the source; drawn as a projected 3D view).
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('An eigenvector of the rotation', { source = 251 })
  local view = scene.rotation_view
  scene:play(m.ChangeValue(view.axis_on, 1, { run_time = 1.5 }), view.orbit(1.5))
  scene:play(m.ChangeValue(view.turn, 4 * math.pi / 3, { run_time = 3 }), view.orbit(3))
end
