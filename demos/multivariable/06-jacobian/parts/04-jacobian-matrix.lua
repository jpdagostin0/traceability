-- Blackboard: the Jacobian matrix of partial derivatives, evaluated at the
-- point (-2, 1), and its determinant. No manim source (the video's
-- handwriting): rebuilt from the captions.
--
-- Adapted from 3Blue1Brown's (Grant Sanderson's) "The Jacobian determinant"
-- for Khan Academy. CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local B = require 'parts.board'

local function partial(f, v, color)
  return B.tex('\\frac{\\partial ' .. f .. '}{\\partial ' .. v .. '}', color)
end

return function(scene)
  scene:section('The matrix of the zoomed-in map', { source = 204 })
  scene:clear()
  local f = B.ctx.f
  f:scale(0.7)
  f:to_corner(m.UL, 0.5)
  scene:play(m.FadeIn(f))

  scene:section('The Jacobian', { source = 220 })
  local mat = B.matrix({
    { '\\frac{\\partial f_1}{\\partial x}', '\\frac{\\partial f_1}{\\partial y}' },
    { '\\frac{\\partial f_2}{\\partial x}', '\\frac{\\partial f_2}{\\partial y}' },
  }, { h_buff = 1.8, v_buff = 1.9 })
  local e = mat:get_mob_matrix()
  local entries = {
    { partial('f_1', 'x', B.F1), partial('f_1', 'y', B.F1) },
    { partial('f_2', 'x', B.F2), partial('f_2', 'y', B.F2) },
  }
  local brackets = mat:get_brackets()
  local lhs = B.tex('J =')
  local det = B.tex('\\det')
  local at = B.tex('(-2, 1)')
  local row = m.VGroup(det, lhs, mat, at)
  row:arrange(m.RIGHT, 0.25)
  row:move_to({ 0.5, -0.5, 0 })
  for i = 1, 2 do for j = 1, 2 do entries[i][j]:move_to(e[i][j]) end end
  B.write(scene, 1.5, lhs, brackets[1])
  scene:wait(5)
  B.write(scene, 2, entries[1][1])
  scene:wait(4)
  B.write(scene, 2, entries[2][1])
  scene:section('With respect to y', { source = 241 })
  B.write(scene, 2, entries[1][2])
  scene:wait(4)
  B.write(scene, 2, entries[2][2])
  scene:section('Close off the matrix', { source = 255 })
  B.write(scene, 1, brackets[2])

  scene:section('Evaluate at a point', { source = 258 })
  scene:wait(5)
  B.write(scene, 1.5, at)

  scene:section('Its determinant', { source = 271 })
  scene:wait(3)
  B.write(scene, 1.5, det)
  scene:play(m.FadeOut(lhs))
  B.ctx.jacobian = m.VGroup(mat:get_brackets(), entries[1][1], entries[1][2], entries[2][1], entries[2][2])
  B.ctx.jacobian_extras = m.VGroup(det, at)
end
