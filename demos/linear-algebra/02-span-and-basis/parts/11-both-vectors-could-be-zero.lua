-- BothVectorsCouldBeZero: both vectors shrink to the origin.
--
-- Adapted from 3Blue1Brown's "Linear combinations, span, and basis vectors"
-- (_2016/eola/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Both could be zero', { source = 233 })
  scene:clear()
  local plane = scene:add_plane()
  plane:fade(0.7)
  local v1 = scene:add_vector({ 1, 2 }, { color = C.V_COLOR })
  local v2 = scene:add_vector({ 3, -1 }, { color = C.W_COLOR })
  scene:play(m.Transform(v1, m.Dot(m.ORIGIN)))
  scene:play(m.Transform(v2, m.Dot(m.ORIGIN)))
  scene:wait()
end
