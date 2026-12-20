-- ThreeDShowRotation: a rotation in space turns i-hat, j-hat and k-hat (an empty class in the source; drawn as a projected 3D view).
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('A rotation in space', { source = 247 })
  scene:clear()
  local R = require 'parts.rotation'
  local view = R.new(scene)
  scene.rotation_view = view
  scene:play(m.ChangeValue(view.shown, 1, { run_time = 1 }), view.orbit(1))
  scene:play(m.ChangeValue(view.turn, 2 * math.pi / 3, { run_time = 2.5 }), view.orbit(2.5))
end
