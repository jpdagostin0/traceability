-- YouWouldntDoThisEveryTime: nobody redoes the algebra; d(t cubed)/dt =
-- 3 t squared is learned once, and the next video shows such rules
-- geometrically. A TeacherStudentsScene with stand-in pi creatures.
--
-- Adapted from 3Blue1Brown's "The paradox of the derivative"
-- (_2017/eoc/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section("You wouldn't do this every time", { source = 812 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  local students = staging:get_students()
  for i, mode in ipairs({ 'pleading', 'guilty', 'hesitant' }) do students[i]:change_mode(mode) end
  scene:add(staging:get_pi_creatures())
  staging:teacher_says("You wouldn't do this \\\\ every time")
  staging:play_student_changes({ 'happy', 'happy', 'happy' })
  scene:wait(2)
  staging:student_says('$\\frac{d(t^3)}{dt} = 3t^2$', { kind = 'thought' })
  scene:wait(3)

  scene:section('The next video', { source = 825 })
  local series = m.VideoSeries()
  series:set_width(m.FRAME_WIDTH - 1)
  series:to_edge(m.UP)
  local this_video, next_video = series[2], series[3]
  this_video:save_state()
  this_video:set_color(m.YELLOW)
  scene:play(m.FadeIn(series, { lag_ratio = 0.5 }))
  scene:play(m.Restore(this_video), next_video:animate():set_color(m.YELLOW):shift(m.DOWN * 0.5))
  scene:wait(2)
end
