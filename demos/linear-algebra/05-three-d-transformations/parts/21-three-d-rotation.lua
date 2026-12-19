-- ThreeDRotation: one rotation in space, 120 degrees about the axis
-- through (1, -1, 1): hard to describe as it is.
--
-- Adapted from 3Blue1Brown's "Three-dimensional linear transformations"
-- (_2016/eola/footnote.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local R = require 'parts.rotation'

return function(scene)
  scene:section('A rotation in 3D', { source = 228 })
  local body = R.setup(scene)
  local axis = m.Line({ -2, 2, -2 }, { 2, -2, 2 }, { color = m.YELLOW, stroke_width = 2 })
  scene:play(m.Create(axis))
  scene:play(R.rotate(body, 2 * math.pi / 3, { 1, -1, 1 }, 4))
  scene:play(m.FadeOut(axis))
end
