-- ThreeDVectorSpan (an empty class: 3D footage, rebuilt): two vectors in
-- space, every combination of them, and the flat sheet their tips trace.
--
-- Adapted from 3Blue1Brown's "Linear combinations, span, and basis vectors"
-- (_2016/eola/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local span3d = require 'parts.span3d'

return function(scene)
  scene:section('Two vectors in space', { source = 373 })
  local st = span3d.setup(scene)
  span3d.grow(st, span3d.V, C.V_COLOR)
  span3d.grow(st, span3d.W, C.W_COLOR)
  scene:wait()
  scene:section('Turning two knobs', { source = 385 })
  span3d.start_combination(st)
  for _, pair in ipairs({ { 1.5, 0.5 }, { -0.5, 1.2 }, { -1.2, -0.8 }, { 0.8, -1.4 }, { 1.3, 1.1 } }) do
    span3d.move(st, pair, { trail = true })
  end
  scene:section('The span is a flat sheet', { source = 396 })
  local sheet = span3d.sheet(span3d.V, span3d.W)
  scene:play(m.FadeIn(sheet, { run_time = 2 }))
  scene:begin_ambient_camera_rotation(0.12)
  span3d.move(st, { -1, 1.5 }, { trail = true })
  span3d.move(st, { 1.6, -0.6 }, { trail = true })
  scene:wait(6)
  scene:stop_ambient_camera_rotation()
end
