-- OurKind: where there is circular symmetry, pi thrives.
--
-- Adapted from 3Blue1Brown's "Why pi is in the normal distribution (beyond
-- integral tricks)" (_2023/gauss_int/supplements.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  C.start(scene, 'Where there is circular symmetry', 544)
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  staging:play_student_changes({ 'pondering', 'thinking', 'pondering' }, { look_at = 2 * m.UP })
  staging:teacher_says('Where there is \\\\ circular symmetry, \\\\ our kind thrives', { target_mode = 'hooray' })
  staging:play_student_changes({ 'happy', 'thinking', 'tease' })
  staging:look_at(2 * m.UP)
  scene:wait(6)
end
