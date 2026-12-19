-- ThirdVectorOnSpanOfFirstTwo (an empty class: 3D footage, rebuilt): u lies
-- on the sheet of v and w, and scaling it never leaves the sheet.
--
-- Adapted from 3Blue1Brown's "Linear combinations, span, and basis vectors"
-- (_2016/eola/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local span3d = require 'parts.span3d'

return function(scene)
  scene:section('u on the sheet', { source = 448 })
  local st = span3d.setup(scene)
  local sheet = span3d.sheet(span3d.V, span3d.W)
  scene:add(sheet)
  span3d.grow(st, span3d.V, C.V_COLOR)
  span3d.grow(st, span3d.W, C.W_COLOR)
  span3d.grow(st, span3d.U_ON, C.U_COLOR)
  span3d.start_combination(st)
  scene:begin_ambient_camera_rotation(0.1)
  for _, s in ipairs({ { 0.5, 0.8, 1.8 }, { 0.5, 0.8, -1.5 }, { -0.6, 0.4, 0.8 }, { 1, -0.5, 2 } }) do
    span3d.move(st, s, { trail = true })
  end
  scene:wait(1)
  scene:stop_ambient_camera_rotation()
end
