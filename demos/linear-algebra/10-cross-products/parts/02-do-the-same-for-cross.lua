-- DoTheSameForCross: the teacher proposes the same treatment for cross products.
--
-- Adapted from 3Blue1Brown's "Cross products" (_2016/eola/chapter8.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('The same for cross products', { source = 18 })
  scene:clear()
  C.flat(scene)
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  local words = m.TexText("Let's do the same \\\\ for", 'cross products', { arg_separator = ' ' })
  words:set_color_by_tex('cross products', m.YELLOW)
  staging:teacher_says(words, { target_mode = 'surprised' })
  -- random_blink(2)
  staging:blink(staging:get_students()[1])
  scene:wait(0.5)
  staging:blink()
  staging:play_student_changes({ 'pondering' })
  staging:blink(staging:get_students()[3])
end
