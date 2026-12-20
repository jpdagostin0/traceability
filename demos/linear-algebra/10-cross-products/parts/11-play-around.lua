-- PlayAround: play with the idea if you wish to understand it; a student
-- thinks about it.
--
-- Adapted from 3Blue1Brown's "Cross products" (_2016/eola/chapter8.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Play around with it', { source = 251 })
  scene:clear()
  C.flat(scene)
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  staging:teacher_says('Play with the idea if \\\\ you wish to understand it')
  staging:play_student_changes({ 'pondering', 'happy', 'happy' })
  -- random_blink(2)
  staging:blink(staging:get_students()[2])
  staging:blink()
  local student = staging:get_students()[1]
  local bubble = staging:says(student, m.VGroup(), { kind = 'thought' })
  -- zoom_in_on_thought_bubble: the bubble grows to fill the screen.
  local others = {}
  for _, mob in ipairs(scene.mobjects) do
    if mob ~= bubble then others[#others + 1] = m.FadeOut(mob) end
  end
  others[#others + 1] = m.ApplyMethod(bubble, function(b)
    b:set_height(m.FRAME_HEIGHT * 1.6)
    b:move_to(m.ORIGIN)
  end)
  others[#others + 1] = { run_time = 1.5 }
  scene:play(unpack(others))
  scene:play(m.FadeOut(bubble))
end
