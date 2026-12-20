-- AskWhyRewriteIt (_2019/diffyq/part2/pi_scenes.py), a cutaway inside
-- DiscreteSetup: a student asks "Why?", the teacher answers "One step closer
-- to derivatives". The discrete scene's mobjects come back afterwards.
--
-- Adapted from 3Blue1Brown's "But what is a partial differential
-- equation? | DE2" (github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Why rewrite it?', { source = 595 })
  local saved = {}
  for i, mob in ipairs(scene.mobjects) do saved[i] = mob end
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  staging:student_says('Why?', { index = 2 })
  staging:teacher_says('One step closer\\\\to derivatives')
  staging:play_student_changes({ 'thinking', 'thinking', 'thinking' }, { look_at = m.vec(-4, 2, 0) })
  scene:wait(1)
  scene:clear()
  C.flat(scene)
  scene:add(unpack(saved))
end
