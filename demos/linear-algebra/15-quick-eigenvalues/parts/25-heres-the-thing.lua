-- HeresTheThing: "Wait, why?" -- the Pauli example is somewhat
-- self-defeating.
--
-- Adapted from 3Blue1Brown's "A quick trick for computing eigenvalues"
-- (_2021/quick_eigen.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, "Wait, why? Here's the thing", 498)
  local staging = m.TeacherStudents(scene)
  local teacher, students = staging.teacher, staging:get_students()
  local screen = staging:get_screen()
  -- TeacherStudentsScene's screen is only a place to look at (not drawn).
  scene:add(staging:get_pi_creatures())
  staging:student_says('Wait, why?', { target_mode = 'raise_right_hand', index = 3,
    added_anims = { students[3]:animate():look_at(screen) } })
  C.play(scene, C.change_students(staging, { 'maybe', 'confused', 'raise_right_hand' }, screen),
    teacher:animate():change('happy'))
  scene:wait(3)

  scene:section("Here's the thing", { source = 512 })
  staging:teacher_says(m.TexText("Here's the thing..."), { target_mode = 'hesitant',
    added_anims = C.change_students(staging, { 'sassy', 'plain', 'hesitant' }) })
  scene:wait(2)
  staging:remove_bubbles()
  staging:look_at(screen)
  staging:play_student_changes({ 'tease', 'thinking', 'happy' }, { look_at = screen })
  scene:wait(3)
  local words = m.TexText('Somewhat\\\\ self-defeating')
  words:next_to(screen, m.RIGHT)
  words:shift(m.RIGHT)
  C.play(scene, teacher:animate():change('guilty'), C.change_students(staging, { 'sassy', 'hesitant', 'sassy' }),
    m.Write(words))
  scene:wait(4)
end
