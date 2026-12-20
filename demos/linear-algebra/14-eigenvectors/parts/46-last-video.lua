-- LastVideo: a cutaway to the last chapter, change of basis.
--
-- Adapted from 3Blue1Brown's "Eigenvectors and eigenvalues" (_2016/eola/chapter10.py
-- of github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
local C = require 'parts.common'

return function(scene)
  scene:section('Last chapter: change of basis', { source = 897 })
  local saved = {}
  for k, mob in ipairs(scene.mobjects) do saved[k] = mob end
  scene:clear()
  local title = m.TexText('Last chapter: Change of basis')
  title:to_edge(m.UP)
  local rect = m.Rectangle({ width = 16, height = 9, color = m.BLUE })
  rect:set_height(6)
  rect:next_to(title, m.DOWN, m.MED_SMALL_BUFF)
  scene:add(title)
  scene:play(m.Create(rect))
  scene:wait()
  -- The next part brings the eigenvector scene back when the video does.
  scene.saved_mobjects = saved
end
