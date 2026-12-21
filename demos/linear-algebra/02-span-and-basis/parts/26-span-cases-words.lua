-- SpanCasesWords, first half: Case 1, u is in the span of v and w. The
-- video never cuts to these words: it stays on the 3D footage, where u
-- grows on the sheet of v and w (TheeDVectorsOnSheet, continued in 27).
--
-- Adapted from 3Blue1Brown's "Linear combinations, span, and basis vectors"
-- (_2016/eola/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local C = require 'parts.common'
local span3d = require 'parts.span3d'

local W = {}

W.run = function(scene)
  scene:section('Two cases', { source = 444 })
  local st = span3d.setup(scene)
  scene:add(span3d.sheet(span3d.V, span3d.W))
  span3d.grow(st, span3d.V, C.V_COLOR)
  span3d.grow(st, span3d.W, C.W_COLOR)
  span3d.grow(st, span3d.U_ON, C.U_COLOR)
  scene:wait()
  scene.span3d_state = st
end

return setmetatable(W, { __call = function(self, scene) return self.run(scene) end })
