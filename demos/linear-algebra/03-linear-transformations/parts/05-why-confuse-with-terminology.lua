-- WhyConfuseWithTerminology: why say transformation instead of function?
-- Because the word suggests movement.
--
-- Adapted from 3Blue1Brown's "Linear transformations and matrices"
-- (_2016/eola/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'
return function(scene)
  scene:section('Why "transformation"?', { source = 62 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  local students = staging:get_students()
  staging:student_says('Why confuse us with \\\\ redundant terminology?')
  local others = { students[1], students[3] }
  scene:play(others[1]:animate():change_mode('confused'), others[2]:animate():change_mode('confused'))
  staging:blink()
  scene:wait()
  local statement = m.TexText('The word', '“transformation”', 'suggests \\\\ that you think using', 'movement',
    { arg_separator = ' ' })
  statement[2]:set_color(m.BLUE)
  statement[4]:set_color(m.YELLOW)
  staging:teacher_says(statement)
  scene:play(others[1]:animate():change_mode('happy'), others[2]:animate():change_mode('happy'))
  staging:blink()
  scene:wait()
end
