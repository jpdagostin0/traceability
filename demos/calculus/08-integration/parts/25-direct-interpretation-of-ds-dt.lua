-- DirectInterpretationOfDsDt: a tiny change in distance over a tiny
-- change in time is velocity. A TeacherStudentsScene with stand-in pi
-- creatures.
--
-- Adapted from 3Blue1Brown's "Integration and the fundamental theorem of
-- calculus" (_2017/eoc/chapter8.py of github.com/3b1b/videos). CC BY-NC-SA
-- 4.0, see demos/LICENSE.
local m = require 'manim'
local V = require 'parts.velocity'

return function(scene)
  scene:section('ds over dT is velocity', { source = 607 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  local equation = m.Tex('{ds', '\\over\\,', 'dT}', '(T)', '=', 'v(T)')
  local ds, over, dt, of_T, equals, v = equation[1], equation[2], equation[3], equation[4], equation[5], equation[6]
  equation:next_to(staging:get_pi_creatures(), m.UP, m.LARGE_BUFF)
  equation:shift(m.RIGHT)
  v:set_color(V.VELOCITY_COLOR)

  local s_words = m.TexText('Tiny change in', 'distance', { arg_separator = ' ' })
  s_words:next_to(ds, m.UL, m.LARGE_BUFF)
  s_words:add(m.Arrow(s_words[2]:get_bottom(), ds:get_left(), { color = m.YELLOW_C }))
  s_words:set_color(V.DISTANCE_COLOR)
  local t_words = m.TexText('Tiny change in', 'time', { arg_separator = ' ' })
  t_words:next_to(dt, m.DL)
  t_words:to_edge(m.LEFT)
  t_words:add(m.Arrow(t_words[2]:get_top(), dt:get_left(), { color = m.YELLOW_C }))
  t_words:set_color(V.TIME_COLOR)

  scene:add(ds, over, dt, of_T)
  local student = staging:get_students()[2]
  for _, pair in ipairs({ { s_words, ds }, { t_words, dt } }) do
    scene:play(m.FadeIn(pair[1], { run_time = 2, lag_ratio = 0.5 }), student:animate():change_mode('raise_right_hand'))
    scene:play(pair[2]:animate():set_color(pair[1]:get_color()))
  end
  scene:wait()
  scene:play(m.Write(m.VGroup(equals, v)))
  staging:play_student_changes({ 'pondering', 'pondering', 'pondering' })
  scene:wait(3)
end
