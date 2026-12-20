-- GoalOfRediscovery: the goal is to rediscover the trick; a quick recap.
--
-- Adapted from 3Blue1Brown's "A quick trick for computing eigenvalues"
-- (_2021/quick_eigen.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'The goal is rediscovery', 17)
  local staging = m.TeacherStudents(scene)
  local teacher = staging.teacher
  scene:add(staging:get_pi_creatures())
  C.play(scene,
    m.PiCreatureSays(teacher, m.TexText('The goal is\\\\ rediscovery')),
    C.change_students(staging, { 'happy', 'tease', 'hooray' }),
    { run_time = 1.5 })
  scene:wait()

  local recap_words = m.Text('Quick recap')
  recap_words:move_to(staging:get_screen(), m.UP)
  C.play(scene,
    m.RemovePiCreatureBubble(teacher, { target_mode = 'raise_right_hand', look_at = recap_words }),
    C.change_students(staging, { 'pondering', 'hesitant', 'pondering' }, recap_words),
    m.GrowFromPoint(recap_words, teacher:get_corner(m.UL)))
  scene:wait(1.5)
end
