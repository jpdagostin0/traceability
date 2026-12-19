-- QuickFootnote: the teacher announces a footnote between chapters. A
-- TeacherStudentsScene: the pi creatures are stand-ins (manim/creatures.lua).
--
-- Adapted from 3Blue1Brown's "Three-dimensional linear transformations"
-- (_2016/eola/footnote.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local S = require 'parts.space'

return function(scene)
  scene:section('Quick footnote', { source = 13 })
  scene:clear()
  S.flat_camera(scene)
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  staging:teacher_says('Quick footnote here...')
  staging:blink()
  local students = staging:get_students()
  students[3]:change_mode('happy')
  staging:look_at(staging:get_teacher(), { who = { students[3] } })
  staging:blink(students[1])
end
