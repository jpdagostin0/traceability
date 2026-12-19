-- NextVideos: more derivative stuff in the videos ahead. A
-- TeacherStudentsScene with stand-in pi creatures.
--
-- Adapted from 3Blue1Brown's "The paradox of the derivative"
-- (_2017/eoc/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Next videos', { source = 999 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  local series = m.VideoSeries()
  series:set_width(m.FRAME_WIDTH - 1)
  series:to_edge(m.UP)
  series[2]:set_color(m.YELLOW)
  scene:add(series, staging:get_pi_creatures())
  local brace = m.Brace(m.VGroup(series[3], series[4], series[5], series[6]))
  local brace_text = brace:get_text('More derivative stuffs')
  scene:play(m.GrowFromCenter(brace), staging:get_teacher():animate():change_mode('raise_right_hand'))
  local anims = { m.Write(brace_text) }
  for _, s in ipairs(staging:get_students()) do anims[#anims + 1] = s:animate():look_at(brace) end
  scene:play(unpack(anims))
  scene:wait(2)
  staging:play_student_changes({ 'thinking', 'thinking', 'thinking' })
  scene:wait(3)
end
