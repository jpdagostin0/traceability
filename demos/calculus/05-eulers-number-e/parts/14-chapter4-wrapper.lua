-- Chapter4Wrapper: a frame for the chain rule intuition of chapter 4.
--
-- Adapted from 3Blue1Brown's "What's so special about Euler's number e?"
-- (_2017/eoc/chapter5.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Chain rule intuition, chapter 4', { source = 559 })
  scene:clear()
  local title = m.TexText('Chapter 4 chain rule intuition')
  title:to_edge(m.UP)
  local rect = m.Rectangle({ width = 16, height = 9 })
  rect:set_height(1.5 * m.FRAME_HEIGHT / 2)
  rect:next_to(title, m.DOWN)
  scene:add(title)
  scene:play(m.Create(rect))
  scene:wait(3)
end
