-- ThirdVectorOutsideSpanOfFirstTwo (an empty class: 3D footage, rebuilt):
-- u points off the sheet; scaling it sweeps the sheet through all of space.
--
-- Adapted from 3Blue1Brown's "Linear combinations, span, and basis vectors"
-- (_2016/eola/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local span3d = require 'parts.span3d'

return function(scene)
  scene:section('u off the sheet', { source = 466 })
  local st = span3d.setup(scene)
  local sheet = span3d.sheet(span3d.V, span3d.W)
  scene:add(sheet)
  span3d.grow(st, span3d.V, C.V_COLOR)
  span3d.grow(st, span3d.W, C.W_COLOR)
  span3d.grow(st, span3d.U_OFF, C.U_COLOR)
  span3d.start_combination(st)
  span3d.move(st, { 0.6, -0.4, 1.4 }, { trail = true })
  scene:section('Sweeping the sheet through space', { source = 475 })
  -- As c changes, the sheet of a v + b w moves along c u.
  local moving = span3d.sheet(span3d.V, span3d.W, { color = m.BLUE_D, opacity = 0.35 })
  scene:add(moving)
  scene:begin_ambient_camera_rotation(0.1)
  for _, c in ipairs({ 1.4, -1.2, 1.6, 0.4 }) do
    local target = span3d.sheet(span3d.V, span3d.W, { color = m.BLUE_D, opacity = 0.35, shift = span3d.U_OFF * c })
    span3d.move(st, { 0.6, -0.4, c }, { run_time = 3, wait = 0.3, added_anims = { m.Transform(moving, target, { run_time = 3 }) } })
    scene:add(span3d.sheet(span3d.V, span3d.W, { color = m.BLUE_E, opacity = 0.12, shift = span3d.U_OFF * c }))
  end
  scene:section('Three scalars, three dimensions', { source = 485 })
  for _, s in ipairs({ { -1, 1, -0.8 }, { 1.2, 0.6, 0.9 }, { -0.4, -1.1, 1.5 } }) do
    span3d.move(st, s, { trail = true })
  end
  scene:wait(4)
  scene:stop_ambient_camera_rotation()
end
