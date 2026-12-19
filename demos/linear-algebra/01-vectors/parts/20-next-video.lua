-- NextVideo: linear combinations, span and bases come next.
--
-- Adapted from 3Blue1Brown's "Vectors" (_2016/eola/chapter1.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Next video', { source = 567 })
  scene:clear()
  local title = m.TexText('Next video: Linear combinations, span, and bases')
  if title:get_width() > m.FRAME_WIDTH - 1 then title:set_width(m.FRAME_WIDTH - 1) end
  title:to_edge(m.UP)
  local rect = m.Rectangle({ width = 16, height = 9, color = m.BLUE })
  rect:set_height(6)
  rect:next_to(title, m.DOWN)

  scene:add(title)
  scene:play(m.ShowCreation(rect))
  scene:wait()
end
