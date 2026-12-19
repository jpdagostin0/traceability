-- Chapter2Wrapper: a frame for chapter 2, where distance was known and
-- velocity was wanted.
--
-- Adapted from 3Blue1Brown's "Integration and the fundamental theorem of
-- calculus" (_2017/eoc/chapter8.py of github.com/3b1b/videos). CC BY-NC-SA
-- 4.0, see demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Chapter 2 in reverse', { source = 108 })
  scene:clear()
  local title = m.TexText('Chapter 2: The paradox of the derivative')
  title:to_edge(m.UP)
  local rect = m.Rectangle({ width = 16, height = 9, color = m.WHITE })
  rect:set_height(1.5 * m.FRAME_HEIGHT / 2)
  rect:next_to(title, m.DOWN)
  scene:add(title)
  scene:play(m.Create(rect))
  scene:wait(3)
end
