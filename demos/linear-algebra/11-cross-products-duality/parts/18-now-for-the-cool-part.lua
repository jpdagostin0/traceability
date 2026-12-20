-- NowForTheCoolPart: the same question, answered geometrically
-- (stand-in pi creatures).
--
-- Adapted from 3Blue1Brown's "Cross products in the light of linear
-- transformations" (_2016/eola/chapter8p2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Now for the cool part', { source = 561 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  staging:teacher_says('Now for the \\\\ cool part')
  staging:play_student_changes({ 'happy', 'happy', 'happy' })
  staging:blink()
  staging:blink(staging:get_students()[3])
  scene:section('Geometrically', { source = 568 })
  staging:teacher_says("Let's answer the same question, \\\\ but this time geometrically")
  staging:play_student_changes({ 'pondering', 'pondering', 'pondering' })
  staging:blink()
  staging:blink(staging:get_students()[1])
end
