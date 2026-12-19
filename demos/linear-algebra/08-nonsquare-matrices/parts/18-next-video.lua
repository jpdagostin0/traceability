-- NextVideo: dot products and duality come next.
--
-- Adapted from 3Blue1Brown's "Nonsquare matrices as transformations between
-- dimensions" (_2016/eola/footnote2.py of github.com/3b1b/videos).
-- CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Next video: dot products and duality', { source = 239 })
  scene:clear()
  C.flat(scene)
  local title = m.TexText('Next video: Dot products and duality')
  title:set_width(m.FRAME_WIDTH - 2)
  title:to_edge(m.UP)
  local rect = m.Rectangle({ width = 16, height = 9, color = m.BLUE })
  rect:set_height(6)
  rect:next_to(title, m.DOWN)

  scene:add(title)
  scene:play(m.Create(rect))
  scene:wait()
end
