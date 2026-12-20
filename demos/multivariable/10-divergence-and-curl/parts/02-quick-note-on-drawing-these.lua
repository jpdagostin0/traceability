-- QuickNoteOnDrawingThese: the teacher announces a note on drawing
-- vector fields. A TeacherStudentsScene: the pi creatures are stand-ins
-- (see manim/creatures.lua).
--
-- Adapted from 3Blue1Brown's "Divergence and curl" (_2018/div_curl.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local D = require 'parts.div_curl'

return function(scene)
  scene:section('Quick note on drawing these', { source = 30 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  local students = staging:get_students()
  for i, mode in ipairs({ 'confused', 'erm', 'sassy' }) do students[i]:change_mode(mode) end
  staging:teacher_says(m.TexText('Quick note on \\\\ drawing vector fields'))
  staging:look_at(staging:get_screen())
  scene:wait(3)
end
