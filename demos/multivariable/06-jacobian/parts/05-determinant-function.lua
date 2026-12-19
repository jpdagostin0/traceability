-- Blackboard: for f = (x + sin y, y + sin x) the Jacobian is
-- [[1, cos y], [cos x, 1]], its determinant 1 - cos(x) cos(y), and at
-- (-2, 1) that is about 1 - (-0.42)(0.54) = 1.227. No manim source (the
-- video's handwriting): rebuilt from the captions.
--
-- Adapted from 3Blue1Brown's (Grant Sanderson's) "The Jacobian determinant"
-- for Khan Academy. CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local B = require 'parts.board'

return function(scene)
  scene:section('Our example', { source = 284 })
  scene:play(m.FadeOut(B.ctx.jacobian_extras))
  local jac = B.ctx.jacobian
  scene:play(jac:animate():scale(0.8):move_to({ -3.2, -0.6, 0 }))
  local eq = B.tex('=')
  eq:next_to(jac, m.RIGHT, 0.3)
  local mat = B.matrix({ { '1', '\\cos(y)' }, { '\\cos(x)', '1' } }, { h_buff = 1.9, v_buff = 1.2 })
  mat:next_to(eq, m.RIGHT, 0.3)
  local e = mat:get_mob_matrix()
  local entries = {
    { B.tex('1', B.F1), B.tex('\\cos(y)', B.F1) },
    { B.tex('\\cos(x)', B.F2), B.tex('1', B.F2) },
  }
  for i = 1, 2 do for j = 1, 2 do entries[i][j]:move_to(e[i][j]) end end
  local brackets = mat:get_brackets()
  scene:wait(1)
  B.write(scene, 1.5, eq, brackets[1], brackets[2], entries[1][1])
  scene:section('Bottom right', { source = 296 })
  B.write(scene, 1, entries[2][2])
  scene:section('Cosine functions', { source = 302 })
  scene:wait(2)
  B.write(scene, 1.5, entries[2][1])
  scene:section('cos(y)', { source = 311 })
  scene:wait(2)
  B.write(scene, 1.5, entries[1][2])
  -- The narration here runs faster than 4.5 words per second: room for it.
  scene:section('Functions of x and y', { source = 316.8 })
  scene:wait(7.4)

  scene:section('The determinant as a function', { source = 323 })
  local new_mat = m.VGroup(brackets, entries[1][1], entries[1][2], entries[2][1], entries[2][2])
  scene:play(m.FadeOut(B.ctx.f), m.FadeOut(jac), m.FadeOut(eq),
    new_mat:animate():scale(0.85):move_to({ -3.5, 2.2, 0 }))
  local det = B.tex('\\det')
  det:next_to(new_mat, m.LEFT, 0.25)
  scene:wait(4)
  B.write(scene, 1, det)
  scene:section('The same procedure', { source = 335.84 })
  scene:wait(2)
  scene:section('Take the diagonals', { source = 337.48 })

  scene:section('Multiply the diagonals', { source = 340 })
  local diag = m.VGroup(B.tex('='), B.tex('1 \\cdot 1'))
  local off = B.tex('- \\cos(x)\\cos(y)')
  diag:arrange(m.RIGHT, 0.25)
  diag:next_to(new_mat, m.RIGHT, 0.4)
  off:next_to(diag, m.RIGHT, 0.25)
  scene:wait(2)
  B.write(scene, 1.5, diag)
  scene:section('Subtract the other diagonal', { source = 346 })
  scene:wait(2)
  B.write(scene, 2.5, off)

  scene:section('Plug in (-2, 1)', { source = 357 })
  local plug = B.tex('\\det J(-2, 1) = 1 - \\cos(-2)\\cos(1)')
  plug:move_to({ 0, 0, 0 })
  scene:wait(3)
  B.write(scene, 2, plug)
  scene:section('cos(-2)', { source = 367 })
  local c1 = B.tex('\\cos(-2) \\approx -0.42', B.F2)
  c1:move_to({ -3.3, -1.4, 0 })
  scene:wait(3)
  B.write(scene, 2, c1)
  scene:section('cos(1)', { source = 376 })
  local c2 = B.tex('\\cos(1) \\approx 0.54', B.F1)
  c2:move_to({ 3.3, -1.4, 0 })
  scene:wait(3)
  B.write(scene, 2, c2)
  scene:section('Their product', { source = 387 })
  local prod = B.tex('\\cos(-2)\\cos(1) \\approx -0.227')
  prod:move_to({ 0, -2.6, 0 })
  scene:wait(4)
  B.write(scene, 2, prod)
  scene:section('The Jacobian determinant at (-2, 1)', { source = 397 })
  local result = B.tex('\\det J(-2, 1) \\approx 1.227', m.YELLOW)
  result:move_to({ 0, -3.6, 0 })
  scene:wait(7)
  B.write(scene, 2, result)
  local box = m.SurroundingRectangle(result, { color = m.YELLOW })
  scene:section('Stretched by about 1.2', { source = 413 })
  scene:play(m.ShowCreation(box))
  B.ctx.det_function = m.VGroup(det, new_mat, diag, off)
  B.ctx.evaluation = m.VGroup(plug, c1, c2, prod, result, box)
end
