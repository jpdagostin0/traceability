-- NextVideo: the next video, implicit differentiation; x^2 + y^2 = 1
-- becomes 2x dx + 2y dy = 0 beside the unit circle and a tangent line. A
-- TeacherStudentsScene with stand-in pi creatures.
--
-- Adapted from 3Blue1Brown's "Visualizing the chain rule and product rule"
-- (_2017/eoc/chapter4.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Next video', { source = 935 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  local series = m.VideoSeries():to_edge(m.UP)
  local next_video = series[5]
  local pre_expression = m.Tex('x', '^2', '+', 'y', '^2', '=', '1')
  local d_expression = m.Tex('2', 'x', '\\,dx', '+', '2', 'y', '\\,dy', '=', '0')
  local expression = pre_expression
  for _, mob in ipairs({ expression, d_expression }) do
    mob:scale(1.2)
    mob:next_to(staging:get_teacher():get_corner(m.UL), m.UP, m.MED_LARGE_BUFF)
    mob:shift_onto_screen()
  end
  local axes = m.Axes({ x_range = { -3, 3, 1 }, y_range = { -2, 2, 1 }, x_length = 6, y_length = 4,
    axis_config = { color = m.GREY, include_tip = false } })
  axes:add(m.Circle({ color = m.YELLOW, arc_center = axes:c2p(0, 0) }))
  local line = m.Line(axes:c2p(0, math.sqrt(2)), axes:c2p(math.sqrt(2), 0))
  line:scale(1.5)
  axes:add(line)
  axes:scale(0.5)
  axes:next_to(d_expression, m.LEFT)

  scene:add(series, staging:get_pi_creatures())
  staging:get_teacher():change_mode('raise_right_hand')
  scene:play(next_video:animate():shift(m.DOWN * 0.5):set_color(m.YELLOW))
  scene:wait()
  scene:play(m.Write(expression))
  staging:play_student_changes({ 'pondering', 'pondering', 'pondering' })
  scene:play(m.FadeIn(axes))
  scene:wait()
  scene:play(m.Transform(expression, d_expression, { path_arc = math.pi / 2 }))
  scene:wait()
  scene:play(m.Rotate(line, math.pi / 4, { about_point = axes:c2p(0, 0), rate_func = m.wiggle, run_time = 3 }))
  scene:wait(2)
end
