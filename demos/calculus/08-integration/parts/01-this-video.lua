-- ThisVideo: the series, this chapter's integral, and the claim that the
-- derivative of the integral up to T is v(T). A TeacherStudentsScene with
-- stand-in pi creatures.
--
-- Adapted from 3Blue1Brown's "Integration and the fundamental theorem of
-- calculus" (_2017/eoc/chapter8.py of github.com/3b1b/videos). CC BY-NC-SA
-- 4.0, see demos/LICENSE.
local m = require 'manim'
local V = require 'parts.velocity'

return function(scene)
  scene:section('Integrals invert derivatives', { source = 31 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  local teacher = staging:get_teacher()
  scene:add(staging:get_pi_creatures())
  local series = m.VideoSeries()
  series:to_edge(m.UP)
  local this_video = series[8]
  this_video:save_state()
  local next_video = series[9]

  local formula = m.Tex('\\frac{d}{dT}', '\\int_0^T', 'v(t)', '\\,dt', '=', 'v(T)')
  formula:set_color_by_tex('v', V.VELOCITY_COLOR)
  formula:next_to(teacher:get_corner(m.UL), m.UP, m.MED_LARGE_BUFF)
  local deriv, integral, v_t, dt, equals, v_T = formula[1], formula[2], formula[3], formula[4], formula[5], formula[6]

  scene:play(m.FadeIn(series, { lag_ratio = 0.5 }))
  scene:play(this_video:animate():shift(m.DOWN * (this_video:get_height() / 2)):set_color(m.YELLOW),
    teacher:animate():change_mode('raise_right_hand'))
  scene:play(m.Write(m.VGroup(integral, v_t, dt)))
  staging:play_student_changes({ 'erm', 'erm', 'erm' })
  scene:wait()
  scene:play(m.Write(m.VGroup(deriv, equals, v_T)))
  staging:play_student_changes({ 'confused', 'confused', 'confused' })
  scene:wait(3)
  scene:section('One example, then the next video', { source = 39 })
  local int_copy = integral:copy()
  scene:play(m.Restore(this_video),
    next_video:animate():shift(m.DOWN * (next_video:get_height() / 2)):set_color(m.YELLOW),
    int_copy:animate():next_to(next_video, m.DOWN, m.MED_LARGE_BUFF),
    m.FadeOut(formula))
  staging:look_at(next_video)
  scene:wait(2)
end
