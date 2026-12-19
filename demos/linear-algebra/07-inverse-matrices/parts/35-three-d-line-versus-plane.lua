-- ThreeDOntoLine, ThreeDOntoPlane: a solution is harder to come by on a line than on a plane.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local space = require 'parts.space'

return function(scene)
  scene:section('Line versus plane', { source = 468 })
  scene:clear()
  local view = space.new(scene)
  view:add_basis()
  local v = view:add_vector({ 1, 1.5, 0.5 }, { color = m.YELLOW, fixed = true, opacity = 0 })
  local card = space.caption('Onto a line')
  scene:add(view.mob, card)
  scene:play(view:fade_to(v, 1))
  view:apply_matrix(space.LINE, { run_time = 2 })
  scene:wait(2)
  view:reset({ run_time = 1 })
  scene:play(m.Transform(card, space.caption('Onto a plane')))
  view:apply_matrix(space.PLANE, { run_time = 2 })
  scene:wait(2)
  scene:section('Both zero determinant', { source = 476 })
  local det = m.Tex('\\det(A) = 0')
  det:to_corner(m.UR)
  det:add_background_rectangle()
  scene:play(m.Write(det))
  scene:wait(3)
end
