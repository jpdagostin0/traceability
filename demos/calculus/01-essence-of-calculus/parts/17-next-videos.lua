-- NextVideos: a high-level view; the series ahead, and you could have
-- invented this. A TeacherStudentsScene with stand-in pi creatures.
--
-- Adapted from 3Blue1Brown's "The essence of calculus" (_2017/eoc/chapter1.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('What comes next', { source = 944 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  local series = m.VideoSeries():to_edge(m.UP)
  local this_video = series[1]
  this_video:set_color(m.YELLOW)
  scene:add(series, staging:get_pi_creatures())
  staging:teacher_says("That's a high-level view")
  scene:wait()
  staging:remove_bubbles()
  staging:look_at(this_video, { who = staging:get_students() })
  staging:look_at(series)
  local waves = {}
  for i = 1, series:len() do
    local alpha = 0.7 * (i - 1) / (series:len() - 1)
    waves[#waves + 1] = series[i]:animate({ run_time = 3,
      rate_func = m.squish_rate_func(m.there_and_back, alpha, alpha + 0.3) }):shift(m.DOWN * (0.5 * series[i]:get_height()))
  end
  scene:play(unpack(waves))
  scene:wait()
  local student = staging:get_students()[2]
  local everything = m.VGroup(series, staging:get_teacher(), staging:get_students()[1], staging:get_students()[3])
  local words = m.TexText('You could have \\\\ invented this.'):next_to(student, m.UP, m.LARGE_BUFF)
  scene:play(staging:get_teacher():animate():change_mode('plain'))
  scene:play(everything:animate():fade(0.75), student:animate():change_mode('plain'))
  scene:play(m.Write(words), student:animate():look_at(words))
  scene:play(student:animate():change('confused', words))
  scene:wait(3)
  scene:play(student:animate():change_mode('thinking'))
  scene:wait(4)
end
