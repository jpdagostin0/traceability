-- The video cuts the left half to JacobianDeterminantAnimation's zoomed
-- plane around (-2, 1) (dense lines drawn, still), while the board writes the
-- multivariable function [f1(x, y), f2(x, y)] = [x + sin y, y + sin x]. The
-- board has no manim source (the video's handwriting): rebuilt from the
-- video.
--
-- Adapted from 3Blue1Brown's (Grant Sanderson's) "The Jacobian determinant"
-- for Khan Academy. CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local B = require 'parts.board'
local Z = require 'parts.zoom'

return function(scene)
  scene:section('A multivariable function', { source = 123 })
  B.ctx.zoom = Z.setup(scene, m.LEFT * 2 + m.UP)

  local Y = B.YELLOW
  local lhs = B.matrix({ { 'f_1(x, y)' }, { 'f_2(x, y)' } }, { { Y }, { Y } }, Y, { v_buff = 1.05 })
  local eq = B.tex('=', Y)
  local rhs = B.matrix({ { 'x + \\sin(y)' }, { 'y + \\sin(x)' } }, { { Y }, { Y } }, Y, { v_buff = 1.05 })
  local f = m.VGroup(lhs, eq, rhs)
  f:arrange(m.RIGHT, 0.2)
  f:set_width(5.69)
  B.at(f, 0.17, -1.72)
  local l, r = lhs:get_mob_matrix(), rhs:get_mob_matrix()
  B.till(scene, 131)
  B.write(scene, 2, lhs:get_brackets()[1], l[1][1])
  B.till(scene, 137)
  B.write(scene, 2, l[2][1], lhs:get_brackets()[2])

  scene:section('x + sin(y), y + sin(x)', { source = 145 })
  B.write(scene, 1, eq, rhs:get_brackets()[1])
  B.till(scene, 148)
  B.write(scene, 2.5, r[1][1])
  B.till(scene, 153)
  B.write(scene, 2.5, r[2][1], rhs:get_brackets()[2])

  scene:section('Not at all linear', { source = 157 })
  B.ctx.f = f
end
