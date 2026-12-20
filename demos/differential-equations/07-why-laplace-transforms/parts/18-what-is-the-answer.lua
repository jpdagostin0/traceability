-- WhatIsTheAnswer (derivative_supplements.py): a student: "Okay, okay,
-- okay... but what is the actual answer?"
--
-- Adapted from 3Blue1Brown's "Why Laplace transforms are so useful"
-- (_2025/laplace/derivative_supplements.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'But what is the actual answer?', 915)
  local staging = m.TeacherStudents(scene)
  local morty, stds = staging:get_teacher(), staging:get_students()
  scene:add(staging:get_pi_creatures())
  staging:student_says('Okay, okay, okay', { index = 2, target_mode = 'sassy', added_anims = {
    stds[1]:animate():change('erm', stds[2]), stds[3]:animate():change('hesitant', stds[2]),
    morty:animate():change('tease'),
  } })
  scene:wait(2)
  staging:student_says('But...what is\\\\ the actual answer?', { index = 2, target_mode = 'maybe', added_anims = {
    morty:animate():change('guilty'),
  } })
  scene:wait()
  staging:play_student_changes({ 'sassy', 'erm', 'confused' }, { look_at = staging:get_screen() })
  scene:wait(3)
  staging:remove_bubbles()
  scene:play(morty:animate():change('raise_right_hand'))
  staging:play_student_changes({ 'pondering', 'pondering', 'pondering' }, { look_at = m.UR * 4 })
  scene:wait(2)
end
