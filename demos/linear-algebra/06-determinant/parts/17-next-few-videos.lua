-- NextFewVideos: the next few videos.
--
-- Adapted from 3Blue1Brown's "The determinant" (_2016/eola/chapter5.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('The next few videos', { source = 210 })
  scene:clear()
  local icons = m.VGroup()
  local colors = m.color_gradient({ m.BLUE_A, m.BLUE_D }, 10)
  for i = 1, 10 do icons:add(m.VideoIcon({ width = m.FRAME_WIDTH / 12, color = colors[i] })) end
  icons:arrange(m.RIGHT)
  icons:to_edge(m.LEFT)
  scene:play(m.FadeIn(icons, { lag_ratio = 0.5 }), { run_time = 3 })
  scene:wait()
end
