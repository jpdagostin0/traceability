-- PlanForThisVideo (a TeacherStudentsScene): "But what is e^M?" and
-- "And who cares?". The pi creatures are stand-ins (manim/creatures.lua).
--
-- Adapted from 3Blue1Brown's "How (and why) to raise e to the power of a
-- matrix | DE6" (_2021/matrix_exp.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('But what is e to the M?', { source = 61 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  local s = staging:get_students()
  local s0, s1, s2 = s[1], s[2], s[3]
  scene:add(staging:get_pi_creatures())
  scene:play(m.PiCreatureSays(s0, m.TexText('But what\\\\is $e^{M}$?'), { target_mode = 'raise_left_hand' }),
    s1:animate():change('erm', m.UL), s2:animate():change('pondering', m.UL))
  scene:wait()
  scene:play(m.PiCreatureSays(s2, m.TexText('And who cares?'), { target_mode = 'sassy' }),
    s1:animate():change('hesitant', m.UL), staging:get_teacher():animate():change('guilty'))
  scene:wait(3)
  scene:wait(4)
  scene:play(m.RemovePiCreatureBubble(s0), m.RemovePiCreatureBubble(s2))
end
