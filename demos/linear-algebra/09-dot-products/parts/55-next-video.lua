-- NextVideo: cross products in the light of linear transformations.
--
-- Adapted from 3Blue1Brown's "Dot products and duality"
-- (_2016/eola/chapter7.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Next video: cross products', { source = 822 })
  scene:clear()
  local title = m.TexText('Next video: Cross products in the \\\\ light of linear transformations')
  title:set_height(1.2)
  title:to_edge(m.UP, m.MED_SMALL_BUFF / 2)
  local rect = m.Rectangle({ width = 16, height = 9, color = m.BLUE })
  rect:set_height(6)
  rect:next_to(title, m.DOWN)
  scene:add(title)
  scene:play(m.ShowCreation(rect))
  scene:wait()
end
