-- RelevantInNonSpatialCircumstances: div and curl are useful even in
-- problems that are not about space. A TeacherStudentsScene: the pi
-- creatures are stand-ins (see manim/creatures.lua).
--
-- Adapted from 3Blue1Brown's "Divergence and curl" (_2018/div_curl.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local D = require 'parts.div_curl'

return function(scene)
  scene:section('Non-spatial problems', { source = 457 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  staging:teacher_says(m.TexText('\\textbf{div} and \\textbf{curl} are \\\\ even useful in some \\\\ non-spatial problems'),
    { target_mode = 'hooray' })
  staging:play_student_changes({ 'sassy', 'confused', 'hesitant' })
  scene:wait(3)
end
