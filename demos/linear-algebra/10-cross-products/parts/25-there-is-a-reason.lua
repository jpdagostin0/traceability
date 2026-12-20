-- ThereIsAReason: sure, it is a notational trick, but there is a reason for
-- doing it.
--
-- Adapted from 3Blue1Brown's "Cross products" (_2016/eola/chapter8.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('A notational trick, with a reason', { source = 471 })
  scene:clear()
  C.flat(scene)
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  local trick = m.TexText("Sure, it's a \\\\", 'notational', 'trick', { arg_separator = ' ' })
  staging:teacher_says(trick)
  -- random_blink(2)
  staging:blink()
  scene:wait(0.5)
  local words = m.TexText('but there is a\\\\', 'reason', 'for doing it', { arg_separator = ' ' })
  words:set_color_by_tex('reason', m.YELLOW)
  staging:teacher_says(words, { target_mode = 'surprised' })
  staging:play_student_changes({ 'raise_right_hand', 'confused', 'raise_left_hand' })
  staging:blink(staging:get_students()[2])
end
