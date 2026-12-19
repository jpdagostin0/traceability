-- PoseAbstractDerivative: the teacher asks for the derivative of
-- x^2 sin(x); a student asks why. A TeacherStudentsScene with stand-in pi
-- creatures.
--
-- Adapted from 3Blue1Brown's "Derivative formulas through geometry"
-- (_2017/eoc/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Computing derivatives', { source = 12 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  local teacher = staging:get_teacher()
  scene:add(staging:get_pi_creatures())
  local bubble = staging:teacher_says('Given $f(x) = x^2 \\sin(x)$, \\\\ compute $\\frac{df}{dx}(x)$')
  local content_copy = bubble.content:copy()
  staging:play_student_changes({ 'sad', 'confused', 'erm' })
  scene:wait()
  scene:section('Why?', { source = 26 })
  scene:add(content_copy)
  -- The new bubble takes the teacher's away (manim's introduce_bubble).
  local teacher_bubble = staging.bubbles[teacher]
  staging.bubbles[teacher] = nil
  staging:student_says('Why?', { target_mode = 'sassy', added_anims = {
    content_copy:animate():scale(0.8):to_corner(m.UL), m.FadeOut(teacher_bubble),
  } })
  scene:play(teacher:animate():change_mode('pondering'))
  scene:wait(2)
end
