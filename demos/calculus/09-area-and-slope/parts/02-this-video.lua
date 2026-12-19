-- ThisVideo: the series with this ninth video lifted out, and a new view
-- of the fundamental theorem. A TeacherStudentsScene with stand-ins.
--
-- Adapted from 3Blue1Brown's "What does area have to do with slope?"
-- (_2017/eoc/chapter9.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('A new view of the fundamental theorem', { source = 26 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  local series = m.VideoSeries():to_edge(m.UP)
  local this_video = series[9]
  scene:play(m.FadeIn(series, { lag_ratio = 0.5 }))
  scene:play(this_video:animate():shift(m.DOWN * (this_video:get_height() / 2)):set_color(m.YELLOW))
  staging:teacher_says('A new view of \\\\ the fundamental theorem')
  staging:play_student_changes({ 'pondering', 'pondering', 'pondering' })
  scene:wait(3)
end
