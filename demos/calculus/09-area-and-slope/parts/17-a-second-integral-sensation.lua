-- ASecondIntegralSensation: a finite average, (1 + 5 + 4 + 2) / 4, beside a
-- continuum; a sum becomes an integral. A TeacherStudentsScene with
-- stand-in pi creatures.
--
-- Adapted from 3Blue1Brown's "What does area have to do with slope?"
-- (_2017/eoc/chapter9.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('A second integral sensation', { source = 683 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  local teacher = staging:get_teacher()
  local finite_average = m.Tex('{1', '+', '5', '+', '4', '+', '2', '\\over', '4}', { display = true })
  local numbers = m.VGroup(finite_average[1], finite_average[3], finite_average[5], finite_average[7])
  local plusses = m.VGroup(finite_average[2], finite_average[4], finite_average[6])
  local denominator = m.VGroup(finite_average[8], finite_average[9])
  finite_average:to_corner(m.UL)
  finite_average:to_edge(m.LEFT)

  local continuum = m.UnitInterval({ color = m.GREY, unit_size = 6 })
  continuum:next_to(finite_average, m.RIGHT, 2)
  local line = m.Line(continuum:get_left(), continuum:get_right(), { color = m.YELLOW })
  local arrow = m.Arrow(m.DOWN + m.RIGHT, m.ORIGIN)
  arrow:next_to(line:get_start(), m.DR, m.SMALL_BUFF)
  local sigma_to_integral = m.Tex('\\sum \\Leftrightarrow \\int', { display = true })
  sigma_to_integral:next_to(teacher:get_corner(m.UL), m.UP, m.MED_LARGE_BUFF)

  local bubble = staging:teacher_says('A second integral \\\\ sensation')
  staging:play_student_changes({ 'erm', 'erm', 'erm' })
  scene:wait()
  staging.bubbles[teacher] = nil
  scene:play(m.Write(numbers), m.FadeOut(bubble))
  staging:play_student_changes({ 'pondering', 'pondering', 'pondering' }, { look_at = numbers })
  scene:play(m.Write(plusses))
  scene:wait()
  scene:play(m.Write(denominator))
  scene:wait()
  scene:play(m.Write(continuum, { run_time = 2 }))
  staging:play_student_changes({ 'confused', 'confused', 'confused' }, { look_at = continuum })
  scene:play(m.Create(arrow))
  scene:play(arrow:animate():next_to(line:get_end(), m.DR, m.SMALL_BUFF), m.Create(line), { run_time = 2 })
  scene:play(m.FadeOut(arrow))
  scene:wait(2)
  scene:play(m.Write(sigma_to_integral), teacher:animate():change_mode('raise_right_hand'))
  staging:play_student_changes({ 'pondering', 'pondering', 'pondering' }, { look_at = sigma_to_integral })
  scene:wait(3)
end
