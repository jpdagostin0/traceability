-- ThisWasConfusing: the teacher names implicit differentiation and the
-- students are confused.
--
-- Adapted from 3Blue1Brown's "Implicit differentiation, what's going on
-- here?" (_2017/eoc/chapter6.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Something weird', { source = 10 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging.creatures)
  local teacher = staging:get_teacher()
  local words = m.TexText('Implicit differentiation')
  words:move_to(teacher:get_corner(m.UL), m.DR)
  words:set_fill(nil, 0)

  scene:play(teacher:animate():change_mode('raise_right_hand'), words:animate():set_fill(nil, 1):shift(m.UP * 0.5))
  staging:play_student_changes({ 'confused', 'confused', 'confused' }, { look_at = words })
  scene:wait()
  scene:play(teacher:animate():change('confused', words))
  scene:wait(3)
end
