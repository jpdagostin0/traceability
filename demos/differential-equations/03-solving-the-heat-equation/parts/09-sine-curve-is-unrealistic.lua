-- SineCurveIsUnrealistic (_2019/diffyq/part3/pi_creature_scenes.py): a
-- student objects "But that would never happen!"; the teacher raises a hand
-- and the students ponder.
--
-- Adapted from 3Blue1Brown's "Solving the heat equation | DE3"
-- (github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local H = require 'parts.heat'

return function(scene)
  H.begin(scene, 'But that would never happen', 180)
  local staging = m.TeacherStudents(scene)
  scene:add(staging.creatures)
  staging:student_says('But that would\\\\never happen!', { index = 2, target_mode = 'angry' })
  staging.teacher:change_mode('tease')
  staging:play_student_changes({ 'guilty', 'angry', 'hesitant' })
  scene:wait(3)
  staging.teacher:change_mode('raise_right_hand')
  staging:remove_bubbles()
  for _, s in ipairs(staging:get_students()) do s:change_mode('pondering') end
  staging:look_at(m.UP * 3, { who = staging:get_students() })
  scene:wait(5)
end
