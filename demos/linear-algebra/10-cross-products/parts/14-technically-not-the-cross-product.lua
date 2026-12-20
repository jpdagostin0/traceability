-- TechnicallyNotTheDotProduct: that was technically not the cross product
-- (the class name says dot; the words say cross).
--
-- Adapted from 3Blue1Brown's "Cross products" (_2016/eola/chapter8.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Technically not the cross product', { source = 298 })
  scene:clear()
  C.flat(scene)
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  staging:teacher_says('That was technically \\\\ not the cross product')
  staging:play_student_changes({ 'confused' })
  staging:play_student_changes({ 'confused', 'angry' })
  staging:play_student_changes({ 'confused', 'angry', 'sassy' })
  -- random_blink(3)
  staging:blink()
end
