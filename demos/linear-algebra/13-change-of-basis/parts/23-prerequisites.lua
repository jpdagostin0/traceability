-- Prerequisites: linear transformations and matrix multiplication
-- (chapters 3 and 4).
--
-- Adapted from 3Blue1Brown's "Change of basis" (_2016/eola/chapter9.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
return function(scene)
  scene:section('Prerequisites', { source = 535 })
  scene:clear()
  local title = m.TexText('Prerequisites')
  title:to_edge(m.UP)
  local h_line = m.Line(m.LEFT, m.RIGHT):scale(m.FRAME_X_RADIUS)
  h_line:next_to(title, m.DOWN)
  scene:add(title, h_line)
  local prereqs = { m.TexText('Linear transformations'), m.TexText('Matrix multiplication') }
  for i, direction in ipairs({ m.LEFT, m.RIGHT }) do
    local words = prereqs[i]
    local rect = m.Rectangle({ height = 9, width = 16 })
    rect:set_height(3.5)
    rect:next_to(m.ORIGIN, direction, m.MED_SMALL_BUFF)
    rect:set_color(m.BLUE)
    words:next_to(rect, m.UP, m.MED_SMALL_BUFF)
    scene:play(m.Write(words), m.ShowCreation(rect))
  end
  scene:wait()
end
