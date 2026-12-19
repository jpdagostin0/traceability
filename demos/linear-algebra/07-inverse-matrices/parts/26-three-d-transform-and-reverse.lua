-- ThreeDTransformAndReverse, ThreeDInverseRule: A, then A inverse: back where you started.
--
-- Adapted from 3Blue1Brown's "Inverse matrices, column space and null space"
-- (_2016/eola/chapter6.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'
local space = require 'parts.space'

return function(scene)
  scene:section('A inverse A is the identity', { source = 383 })
  scene:clear()
  local view = space.new(scene)
  view:add_basis()
  scene:add(view.mob)
  local form = m.Tex('A^{-1} A =')
  form:scale(1.4)
  local matrix = m.Matrix({ { 1, 0, 0 }, { 0, 1, 0 }, { 0, 0, 1 } })
  matrix:set_column_colors(C.X, C.Y, C.Z)
  matrix:scale(0.8)
  matrix:next_to(form, m.RIGHT)
  local rule = m.VGroup(form, matrix)
  rule:to_corner(m.UL)
  local back = m.BackgroundRectangle(rule)
  scene:add(back, form)
  view:apply_matrix(space.A)
  scene:wait(0.5)
  view:apply_matrix(space.inverse(space.A), { added_anims = { m.Write(matrix) } })
  scene:wait(1)
end
