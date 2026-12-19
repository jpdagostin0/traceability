-- TryOtherExamples: nothing is special about x^2 + y^2 = 25; the teacher
-- writes sin(x) y^2 = x.
--
-- Adapted from 3Blue1Brown's "Implicit differentiation, what's going on
-- here?" (_2017/eoc/chapter6.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Other examples', { source = 645.2 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging.creatures)
  local teacher = staging:get_teacher()
  local formula = m.Tex('\\sin(x)y^2 = x')
  formula:next_to(teacher:get_corner(m.UL), m.UP, m.MED_LARGE_BUFF, m.RIGHT)

  staging:teacher_says(m.VGroup(m.TexText('Nothing special'), m.TexText('about $x^2 + y^2 = 25$'))
    :arrange(m.DOWN, m.SMALL_BUFF))
  scene:wait()
  teacher:change_mode('raise_right_hand')
  staging:remove_bubbles()
  scene:play(m.Write(formula, { run_time = 1 }))
  staging:play_student_changes({ 'pondering', 'pondering', 'pondering' }, { look_at = formula })
  scene:wait(2)
  scene:play(formula:animate():to_corner(m.UL))
  scene:wait()
end
