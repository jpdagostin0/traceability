-- SpanCasesWords, second half: Case 2, u is not in the span of v and w.
-- Here too the video stays on the 3D footage, where u grows off the sheet
-- (continued in 29).
--
-- Adapted from 3Blue1Brown's "Linear combinations, span, and basis vectors"
-- (_2016/eola/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local C = require 'parts.common'
local span3d = require 'parts.span3d'

return function(scene)
  scene:section('Case 2', { source = 462 })
  local st = span3d.setup(scene)
  scene:add(span3d.sheet(span3d.V, span3d.W))
  span3d.grow(st, span3d.V, C.V_COLOR)
  span3d.grow(st, span3d.W, C.W_COLOR)
  span3d.grow(st, span3d.U_OFF, C.U_COLOR)
  scene:wait()
  scene.span3d_state = st
end
