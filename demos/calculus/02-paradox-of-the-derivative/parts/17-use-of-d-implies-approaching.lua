-- UseOfDImpliesApproaching: writing d announces that dt -> 0. A
-- TeacherStudentsScene with stand-in pi creatures.
--
-- Adapted from 3Blue1Brown's "The paradox of the derivative"
-- (_2017/eoc/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
local G = require 'parts.graph-car'

return function(scene)
  scene:section('Notation: d means approaching', { source = 584 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  local statement = m.TexText('Using ``$d$\'\' \\\\ announces that \\\\', ' $dt \\to 0$', { arg_separator = '' })
  statement[2]:set_color(G.TIME_COLOR)
  staging:teacher_says(statement)
  staging:play_student_changes({ 'pondering', 'pondering', 'pondering' })
  scene:wait(4)
end
