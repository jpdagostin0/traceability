-- ThisGetsWeird: the teacher warns that the computation gets weird.
--
-- Adapted from 3Blue1Brown's "Cross products" (_2016/eola/chapter8.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('This gets weird', { source = 415 })
  scene:clear()
  C.flat(scene)
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  staging:teacher_says('This gets weird...', { target_mode = 'sassy' })
  -- random_blink(2)
  staging:blink(staging:get_students()[3])
end
