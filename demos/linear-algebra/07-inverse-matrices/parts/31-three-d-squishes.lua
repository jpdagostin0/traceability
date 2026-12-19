-- ThreeDOntoPlane, ThreeDOntoLine, ThreeDOntoPoint: 3D space squished onto a plane, a line, a point.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local space = require 'parts.space'

--- One squish: the lattice collapses and holds.
local function squish(scene, matrix, caption)
  scene:clear()
  local view = space.new(scene)
  view:add_basis()
  local card = space.caption(caption)
  scene:add(view.mob, card)
  view:apply_matrix(matrix, { run_time = 2 })
  scene:wait()
end

return function(scene)
  scene:section('Squished onto a plane', { source = 428 })
  squish(scene, space.PLANE, 'Onto a plane')
  scene:section('Squished onto a line', { source = 435 })
  squish(scene, space.LINE, 'Onto a line')
  scene:section('Squished onto a point', { source = 438 })
  squish(scene, space.POINT, 'Onto a point')
  local det = m.Tex('\\det(A) = 0')
  det:scale(1.5)
  det:to_corner(m.UR)
  det:add_background_rectangle()
  scene:play(m.Write(det))
  scene:wait(3)
end
