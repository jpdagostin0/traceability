-- WrongButHelpful: the teacher warns that the next idea is wrong.
--
-- Adapted from 3Blue1Brown's "Cramer's rule, explained geometrically"
-- (_2018/cramer.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Wrong, but helpful', { source = 194 })
  local staging = C.teacher_students(scene)
  staging:teacher_says("What's next is wrong, \\\\ but helpful", { run_time = 1 })
  staging:play_student_changes({ 'sassy', 'sad', 'angry' })
  scene:wait(1)
end
