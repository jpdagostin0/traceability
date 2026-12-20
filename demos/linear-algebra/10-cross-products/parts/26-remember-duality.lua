-- RememberDuality: remember duality?
--
-- Adapted from 3Blue1Brown's "Cross products" (_2016/eola/chapter8.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Remember duality?', { source = 486 })
  scene:clear()
  C.flat(scene)
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  local words = m.TexText('Remember ', 'duality', '?')
  words[2]:set_color_by_gradient(m.BLUE, m.YELLOW)
  staging:teacher_says(words, { target_mode = 'sassy' })
  -- random_blink(2)
  staging:blink(staging:get_students()[1])
  staging:blink()
end
