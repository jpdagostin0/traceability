-- NextVideo: linear transformations in three dimensions.
--
-- Adapted from 3Blue1Brown's "Matrix multiplication as composition"
-- (_2016/eola/chapter4.py of github.com/3b1b/videos). CC BY-NC-SA 4.0, see
-- demos/LICENSE.
local m = require 'manim'

return function(scene)
  scene:section('Next video', { source = 587 })
  scene:clear()
  local title = m.TexText('Next video: Linear transformations in three dimensions')
  title:set_width(m.FRAME_WIDTH - 2)
  title:to_edge(m.UP)
  local rect = m.Rectangle({ width = 16, height = 9, color = m.BLUE })
  rect:set_height(6)
  rect:next_to(title, m.DOWN)
  -- The screen showed chapter 5's transformed 3D lattice in the video.
  local still = require('parts.stills').space_still(rect:get_height() * 0.85)
  still:move_to(rect)
  scene:add(still)
  scene:add(title)
  scene:play(m.Create(rect))
  scene:wait()
end
