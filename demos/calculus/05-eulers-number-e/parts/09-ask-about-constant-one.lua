-- AskAboutConstantOne: is there a base whose constant is 1? There is:
-- e = 2.71828... A TeacherStudentsScene with stand-in pi creatures.
--
-- Adapted from 3Blue1Brown's "What's so special about Euler's number e?"
-- (_2017/eoc/chapter5.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('A base with constant 1?', { source = 456 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  local note = m.Tex('{ d(a^', 't', ')', '\\over \\,', 'dt}', '=', 'a^', 't', '(\\text{Some constant})')
  note:set_color_by_tex('t', m.YELLOW)
  note:set_color_by_tex('dt', m.GREEN)
  note:set_color_by_tex('constant', m.BLUE)
  note:to_corner(m.UL)
  scene:add(note)
  staging:student_says('Is there a base where \\\\ that constant is 1?')
  staging:play_student_changes({ 'pondering', 'raise_right_hand', 'thinking' })
  scene:wait(2)
  scene:play(m.FadeOut(note[9], { run_time = 3 }))
  scene:wait()
  staging:teacher_says('There is! \\\\ $e = 2.71828\\dots$', { target_mode = 'hooray' })
  staging:play_student_changes({ 'confused', 'confused', 'confused' })
  scene:wait(3)
end
