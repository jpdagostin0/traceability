-- FollowingVideos: the series ahead revolves around vector addition and
-- scalar multiplication; the last video comes back to them.
--
-- Adapted from 3Blue1Brown's "Vectors" (_2016/eola/chapter1.py and
-- chapter0.py's UpcomingSeriesOfVidoes, github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('The videos ahead', { source = 490 })
  scene:clear()
  local v_sum = m.VGroup(
    m.Vector({ 1, 1 }, { color = m.YELLOW }),
    m.Vector({ 3, 1 }, { color = m.BLUE }):shift(m.RIGHT + m.UP),
    m.Vector({ 4, 2 }, { color = m.GREEN }))
  local scalar_multiplication = m.VGroup(m.Tex('2 \\cdot '), m.Vector({ 1, 1 }, { color = m.YELLOW }), m.Tex('='),
    m.Vector({ 2, 2 }, { color = m.WHITE }))
  scalar_multiplication:arrange(m.RIGHT)
  local both = m.VGroup(v_sum, scalar_multiplication)
  both:arrange(m.RIGHT, 1)
  both:shift(m.DOWN * 2)
  scene:add(both)

  -- UpcomingSeriesOfVidoes
  local colors = m.color_gradient({ m.BLUE_A, m.BLUE_D }, 10)
  local icons = m.VGroup()
  for i = 1, 10 do
    local icon = m.VideoIcon()
    icon:set_fill(colors[i], 1)
    icons:add(icon)
  end
  icons:arrange(m.RIGHT)
  icons:to_edge(m.LEFT)
  icons:shift(m.UP)
  local fades = {}
  for i = 1, 10 do
    local offset = 0.5 * (i - 1) / 9
    fades[#fades + 1] = m.FadeIn(icons[i], { run_time = 5,
      rate_func = function(a) return math.min(math.max(2 * (a - offset), 0), 1) end })
  end
  scene:play(unpack(fades))
  scene:wait()

  scene:section('The last video', { source = 499 })
  local last_video = icons[10]
  scene:play(last_video:animate():set_color(m.YELLOW))
  scene:wait()
  local everything = m.VGroup(both)
  for i = 1, 9 do everything:add(icons[i]) end
  local big_last_video = last_video:copy()
  big_last_video:center()
  big_last_video:set_height(2.5 * m.FRAME_Y_RADIUS)
  big_last_video:set_fill(nil, 0)
  scene:play(everything:animate():shift(m.LEFT * m.FRAME_WIDTH), m.Transform(last_video, big_last_video),
    { run_time = 2 })
end
