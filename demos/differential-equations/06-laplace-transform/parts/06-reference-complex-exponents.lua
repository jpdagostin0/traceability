-- ReferenceComplexExponents: the teacher points back to the last chapter, a
-- student asks why we care.
--
-- Adapted from 3Blue1Brown's "But what is a Laplace Transform?" (_2025/laplace/main_supplements.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local L = require 'parts.laplace'

return function(scene)
  scene:section('Why do we care?', { source = 142 })
  scene:clear()
  L.flat(scene)
  local staging = m.TeacherStudents(scene)
  local screen = staging:get_screen()
  scene:add(staging:get_pi_creatures(), screen)
  staging:play_student_changes({ 'pondering', 'thinking', 'tease' }, { look_at = screen })
  scene:wait(1)
  scene:section('Why the hubbub?', { source = 143 })
  scene:wait(1)
  staging:says(staging:get_students()[3], 'Why?', { target_mode = 'maybe' })
  scene:wait(3)
  staging:remove_bubbles()
  staging:play_student_changes({ 'pondering', 'hesitant', 'pondering' }, { look_at = 3 * m.UP + 3 * m.RIGHT })
  scene:wait(2)
end
