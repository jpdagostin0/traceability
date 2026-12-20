-- NextVideo: eigenvectors and eigenvalues.
--
-- Adapted from 3Blue1Brown's "Change of basis" (_2016/eola/chapter9.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
return function(scene)
  scene:section('Next video', { source = 742 })
  scene:clear()
  local title = m.TexText('Next video: Eigenvectors and eigenvalues')
  title:to_edge(m.UP, m.MED_SMALL_BUFF)
  local rect = m.Rectangle({ width = 16, height = 9, color = m.BLUE })
  rect:set_height(6)
  rect:next_to(title, m.DOWN)
  scene:add(title)
  scene:play(m.ShowCreation(rect))
  scene:wait()
end
