-- SetTheStage: the teacher holds up "Ordinary visual", then
-- "Transformational visual".
--
-- Adapted from 3Blue1Brown's "The other way to visualize derivatives"
-- (_2018/alt_calc.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Ordinary and transformational visuals', { source = 89 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  local screen = staging:get_screen()
  screen:scale(1.25, { about_edge = m.UL })
  scene:add(staging:get_pi_creatures(), screen)
  local ordinary = m.TexText('Ordinary visual')
  local transformational = m.TexText('Transformational visual')
  for _, word in ipairs({ ordinary, transformational }) do
    word:move_to(staging:get_hold_up_spot(), m.DOWN)
    word:shift_onto_screen()
  end
  for _, st in ipairs(staging:get_students()) do st:change_mode('sassy') end
  staging:teacher_holds_up(ordinary)
  scene:wait()
  staging.teacher:change_mode('hooray')
  for _, st in ipairs(staging:get_students()) do st:change_mode('erm') end
  scene:play(ordinary:animate():shift(m.UP), m.FadeInFromDown(transformational))
  scene:wait(3)
  staging:play_student_changes({ 'pondering', 'pondering', 'pondering' }, { look_at = screen })
end
