-- Blackboard: at (0, 1) instead, cos(0) = 1 and the Jacobian determinant is
-- 1 - 0.54 = 0.46 < 1, so areas there should shrink. No manim source (the
-- video's handwriting): rebuilt from the captions.
--
-- Adapted from 3Blue1Brown's (Grant Sanderson's) "The Jacobian determinant"
-- for Khan Academy. CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local B = require 'parts.board'

return function(scene)
  scene:section('Zoom in at (0, 1) instead', { source = 427 })
  local evaluation = B.ctx.evaluation
  scene:play(m.FadeOut(evaluation))
  local plug = B.tex('\\det J(0, 1) = 1 - \\cos(0)\\cos(1)')
  plug:move_to({ 0, 0, 0 })
  scene:wait(5)
  B.write(scene, 2, plug)
  -- Room for the fast narration of the switch to (0, 1).
  scene:wait(3)
  scene:section('Y still equals 1', { source = 437.2 })

  scene:section('cos(0) is exactly 1', { source = 439 })
  local c1 = B.tex('\\cos(0) = 1', B.F2)
  c1:move_to({ -3.3, -1.4, 0 })
  local c2 = B.tex('\\cos(1) \\approx 0.54', B.F1)
  c2:move_to({ 3.3, -1.4, 0 })
  scene:play(m.FadeIn(c2))
  scene:wait(4)
  B.write(scene, 2, c1)

  scene:section('The product is about 0.54', { source = 452 })
  local prod = B.tex('\\cos(0)\\cos(1) \\approx 0.54')
  prod:move_to({ 0, -2.6, 0 })
  scene:wait(2)
  B.write(scene, 2, prod)

  scene:section('1 - 0.54 = 0.46', { source = 462 })
  local result = B.tex('\\det J(0, 1) \\approx 1 - 0.54 = 0.46', m.YELLOW)
  result:move_to({ 0, -3.6, 0 })
  scene:wait(4)
  B.write(scene, 2.5, result)

  scene:section('Less than 1: areas get squished', { source = 474 })
  local box = m.SurroundingRectangle(result, { color = m.YELLOW })
  local less = B.tex('< 1', m.YELLOW)
  less:next_to(box, m.RIGHT, 0.3)
  scene:wait(2)
  scene:play(m.ShowCreation(box), m.Write(less))
  B.ctx.small = m.VGroup(plug, c1, c2, prod, result, box, less)
end
