-- Blackboard: the multivariable function f(x, y) = (f1(x, y), f2(x, y)),
-- here (x + sin y, y + sin x). No manim source (the video's handwriting):
-- rebuilt from the captions.
--
-- Adapted from 3Blue1Brown's (Grant Sanderson's) "The Jacobian determinant"
-- for Khan Academy. CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local B = require 'parts.board'

return function(scene)
  scene:section('A multivariable function', { source = 123 })
  scene:clear()
  local lhs = B.tex('f(x, y) =')
  -- Laid out for the components written in later, so they fit the brackets.
  local mat = B.matrix({ { 'x + \\sin(y)' }, { 'y + \\sin(x)' } }, { v_buff = 1 })
  local group = m.VGroup(lhs, mat)
  group:arrange(m.RIGHT, 0.25)
  group:move_to({ -1, 1, 0 })
  local slots = mat:get_mob_matrix()
  local e = { { B.tex('f_1(x, y)', B.F1) }, { B.tex('f_2(x, y)', B.F2) } }
  e[1][1]:move_to(slots[1][1])
  e[2][1]:move_to(slots[2][1])
  scene:wait(8)
  B.write(scene, 2, lhs, mat:get_brackets()[1], e[1][1])
  scene:wait(2)
  B.write(scene, 1.5, e[2][1], mat:get_brackets()[2])

  scene:section('x + sin(y), y + sin(x)', { source = 145 })
  local first = B.tex('x + \\sin(y)', B.F1)
  local second = B.tex('y + \\sin(x)', B.F2)
  first:move_to(slots[1][1])
  second:move_to(slots[2][1])
  scene:wait(1)
  scene:play(m.ReplacementTransform(e[1][1], first), { run_time = 2 })
  scene:wait(1)
  scene:play(m.ReplacementTransform(e[2][1], second), { run_time = 2 })

  scene:section('Not at all linear', { source = 157 })
  local note = m.TexText('Not linear', { font_size = 40, color = m.GREY_B })
  note:next_to(group, m.DOWN, 0.8)
  scene:play(m.FadeIn(note))
  B.ctx.f = m.VGroup(lhs, mat:get_brackets(), first, second)
  B.ctx.f_note = note
end
