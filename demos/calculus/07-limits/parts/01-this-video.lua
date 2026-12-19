-- ThisVideo: the series so far (derivatives), the integrals ahead, and
-- this video, on limits, between them. A TeacherStudentsScene with
-- stand-in pi creatures.
--
-- Adapted from 3Blue1Brown's "Limits, L'Hopital's rule, and epsilon delta
-- definitions" (_2017/eoc/chapter7.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('This video: limits', { source = 14 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  local teacher = staging:get_teacher()
  local series = m.VideoSeries()
  series:to_edge(m.UP)
  -- series[1:6], series[6], series[7:9] in Python's 0-based indices.
  local deriv_videos = m.VGroup(series[2], series[3], series[4], series[5], series[6])
  local this_video = series[7]
  local integral_videos = m.VGroup(series[8], series[9])
  local video_groups = { deriv_videos, this_video, integral_videos }

  local braces, tex_mobs = {}, {}
  for i, group in ipairs(video_groups) do braces[i] = m.Brace(group) end
  local args = {
    { '{df ', ' \\over \\, ', ' dx}' },
    { '\\lim_{h \\to 0}' },
    { '\\int ', 'f(x)', '\\,dx' },
  }
  for i, a in ipairs(args) do
    local tex = m.Tex(unpack(a))
    tex:set_color_by_tex('f', m.GREEN)
    tex:set_color_by_tex('dx', m.YELLOW)
    tex:next_to(braces[i], m.DOWN)
    tex_mobs[i] = tex
  end
  tex_mobs[3]:shift(m.RIGHT * m.LARGE_BUFF)

  scene:add(series, staging:get_pi_creatures())
  for _, index in ipairs({ 1, 3 }) do
    scene:play(m.ApplyWave(video_groups[index], { direction = m.DOWN }))
    scene:play(m.GrowFromCenter(braces[index]), m.Write(tex_mobs[index], { run_time = 2 }))
  end
  scene:play(this_video:animate():set_color(m.YELLOW), m.GrowFromCenter(braces[2]),
    teacher:animate():change('raise_right_hand', this_video))
  scene:play(m.Write(tex_mobs[2]))
  scene:wait(2)
  scene:play(teacher:animate():change_mode('sassy'))
  scene:wait(2)
end
