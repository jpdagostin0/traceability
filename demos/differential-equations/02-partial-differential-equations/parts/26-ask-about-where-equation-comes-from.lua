-- AskAboutWhereEquationComesFrom (_2019/diffyq/part2/pi_scenes.py): the
-- teacher holds up the heat equation; a student asks "Um...why?".
--
-- Adapted from 3Blue1Brown's "But what is a partial differential
-- equation? | DE2" (github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'Where does it come from?', 475)
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  local teacher = staging:get_teacher()
  local equation = C.d1_equation()
  equation:move_to(staging:get_hold_up_spot(), m.DOWN)
  scene:play(m.FadeInFromDown(equation), teacher:animate():change('raise_right_hand', equation))
  staging:student_says('Um...why?', { index = 3, target_mode = 'sassy' })
  staging:play_student_changes({ 'confused', 'confused', 'sassy' }, { look_at = equation })
  scene:play(teacher:animate():change('pondering', equation))
end
