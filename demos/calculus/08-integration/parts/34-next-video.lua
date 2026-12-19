-- NextVideo: the next chapter in the series, with more integrals. A
-- TeacherStudentsScene with stand-in pi creatures.
--
-- Adapted from 3Blue1Brown's "Integration and the fundamental theorem of
-- calculus" (_2017/eoc/chapter8.py of github.com/3b1b/videos). CC BY-NC-SA
-- 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Next up', { source = 1135 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  local series = m.VideoSeries()
  series:to_edge(m.UP)
  local next_video = series[9]
  local integral = m.Tex('\\int')
  integral:next_to(next_video, m.DOWN, m.LARGE_BUFF)
  scene:play(m.FadeIn(series, { lag_ratio = 0.5 }))
  scene:play(next_video:animate():set_color(m.YELLOW):shift(m.DOWN * (next_video:get_height() / 2)),
    staging:get_teacher():animate():change_mode('raise_right_hand'))
  scene:play(m.Write(integral))
  scene:wait(5)
end
