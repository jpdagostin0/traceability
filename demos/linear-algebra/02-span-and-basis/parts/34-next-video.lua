-- NextVideo: matrices as linear transformations, in a 16:9 frame.
--
-- Adapted from 3Blue1Brown's "Linear combinations, span, and basis vectors"
-- (_2016/eola/chapter2.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Next video', { source = 573 })
  scene:clear()
  local title = m.TexText('Next video: Matrices as linear transformations')
  title:to_edge(m.UP)
  local rect = m.Rectangle({ width = 16, height = 9, color = m.BLUE })
  rect:set_height(6)
  rect:next_to(title, m.DOWN)
  scene:add(title)
  scene:play(m.ShowCreation(rect))
  scene:wait()
end
