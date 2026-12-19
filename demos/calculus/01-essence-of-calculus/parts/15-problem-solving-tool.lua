-- ProblemSolvingTool: the derivative as a problem-solving tool. A
-- TeacherStudentsScene with stand-in pi creatures.
--
-- Adapted from 3Blue1Brown's "The essence of calculus" (_2017/eoc/chapter1.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('A problem-solving tool', { source = 888 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  staging:teacher_says('The derivative is a \\\\ problem-solving tool')
  scene:wait(3)
end
