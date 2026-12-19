-- AnotherFootnote: the teacher announces more footnotes.
--
-- Adapted from 3Blue1Brown's "Nonsquare matrices as transformations between
-- dimensions" (_2016/eola/footnote2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('More footnotes', { source = 11 })
  scene:clear()
  C.flat(scene)
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  staging.teacher:look(m.LEFT)
  staging:teacher_says('More footnotes!', { target_mode = 'surprised', run_time = 1 })
  -- random_blink(2)
  staging:blink(staging:get_students()[2])
  scene:wait(0.6)
  staging:blink()
  scene:wait(0.6)
end
