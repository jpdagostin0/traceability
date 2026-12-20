-- NextVideo: change of basis.
--
-- Adapted from 3Blue1Brown's "Cross products in the light of linear
-- transformations" (_2016/eola/chapter8p2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Next video', { source = 767 })
  scene:clear()
  local title = m.TexText('Next video: Change of basis')
  title:to_edge(m.UP, m.MED_SMALL_BUFF / 2)
  local rect = C.screen_rect(6)
  rect:next_to(title, m.DOWN)
  scene:add(title)
  scene:play(m.Create(rect))
  scene:wait()
end
