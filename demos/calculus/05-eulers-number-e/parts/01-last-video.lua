-- LastVideo: the derivative formulas of the last video, and a student
-- asking about 2^x, 7^x and e^x. A TeacherStudentsScene with stand-in pi
-- creatures.
--
-- Adapted from 3Blue1Brown's "What's so special about Euler's number e?"
-- (_2017/eoc/chapter5.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Derivatives of exponentials?', { source = 14 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  local teacher = staging:get_teacher()
  local series = m.VideoSeries()
  series:to_edge(m.UP)
  local last_video = series[3]
  last_video:save_state()

  local known_formulas = m.VGroup(
    m.Tex('\\frac{d(x^n)}{dx} = nx^{n-1}'),
    m.Tex('\\frac{d(\\sin(x))}{dx} = \\cos(x)'))
  known_formulas:arrange(m.DOWN, m.MED_LARGE_BUFF)
  known_formulas:set_height(2.5)
  local exp_question = m.Tex('2^x', ', 7^x, ', 'e^x', ' ???')

  local last_video_brace = m.Brace(last_video, m.DOWN)
  known_formulas:next_to(last_video_brace, m.DOWN)
  known_formulas:shift(m.LEFT * m.MED_LARGE_BUFF)
  last_video_brace:save_state()
  last_video_brace:shift(m.LEFT * 3)
  last_video_brace:set_opacity(0)

  scene:add(series, staging:get_pi_creatures())
  scene:play(m.Restore(last_video_brace), last_video:animate():set_color(m.YELLOW),
    teacher:animate():change_mode('raise_right_hand'))
  scene:play(m.Write(known_formulas))
  scene:wait()
  staging:student_says(exp_question, { index = 2 })
  teacher:change_mode('pondering')
  scene:wait(3)
  local e_to_x = exp_question:get_part_by_tex('e^x')
  scene:play(teacher:animate():change_mode('raise_right_hand'),
    e_to_x:animate():scale(1.5):set_color(m.YELLOW):next_to(teacher:get_corner(m.UL), m.UP))
  scene:wait(2)
end
