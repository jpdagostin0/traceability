-- NextVideo: approximating functions with higher derivatives is the next
-- chapter, Taylor series.
--
-- Adapted from 3Blue1Brown's "Higher order derivatives" (_2017/eoc/footnote.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Next: Taylor series', { source = 306 })
  scene:clear()
  local title = m.TexText('Chapter 10: Taylor series')
  title:to_edge(m.UP)
  local rect = m.ScreenRectangle({ height = 6 })
  rect:next_to(title, m.DOWN)
  scene:add(rect)
  scene:play(m.Write(title))
  scene:wait()
end
