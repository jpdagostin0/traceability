-- IfOnly (_2019/diffyq/part3/pi_creature_scenes.py): the teacher, angry,
-- "If only!"; the students are confused.
--
-- Adapted from 3Blue1Brown's "Solving the heat equation | DE3"
-- (github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local H = require 'parts.heat'

return function(scene)
  H.begin(scene, 'If only', 396)
  local staging = m.TeacherStudents(scene)
  scene:add(staging.creatures)
  staging:teacher_says('If only!', { target_mode = 'angry' })
  staging:play_student_changes({ 'confused', 'confused', 'confused' }, { look_at = m.UP * 2 + m.LEFT * 2 })
  scene:wait(3)
end
