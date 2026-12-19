-- NextVideo: the series, and the next video's sums, products and
-- compositions. A TeacherStudentsScene with stand-in pi creatures.
--
-- Adapted from 3Blue1Brown's "Derivative formulas through geometry"
-- (_2017/eoc/chapter3.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Next: combining functions', { source = 1016 })
  scene:clear()
  local staging = m.TeacherStudents(scene)
  scene:add(staging:get_pi_creatures())
  local series = m.VideoSeries()
  local next_video = series[4]
  series:to_edge(m.UP)
  local group = m.VGroup(m.Tex('\\frac{d}{dx}(x^3 + x^2)'), m.Tex('\\frac{d}{dx} \\sin(x)x^2'),
    m.Tex('\\frac{d}{dx} \\cos\\left(\\frac{1}{x}\\right)'))
  group:arrange(m.RIGHT, 2 * m.LARGE_BUFF)
  group:next_to(staging:get_pi_creatures(), m.UP, m.LARGE_BUFF)
  scene:play(m.FadeIn(series, { lag_ratio = 0.5, run_time = 3 }))
  staging:look_at(next_video)
  scene:play(next_video:animate():set_color(m.YELLOW):shift(m.DOWN * m.MED_LARGE_BUFF))
  scene:wait()
  for _, mob in ipairs(group.submobjects) do
    scene:play(m.Write(mob, { run_time = 1 }))
    staging:look_at(mob, { run_time = 0.5 })
  end
  scene:wait(3)
end
