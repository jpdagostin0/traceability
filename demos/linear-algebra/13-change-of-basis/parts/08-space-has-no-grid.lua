-- SpaceHasNoGrid: the grid fades; i-hat and j-hat stay.
--
-- Adapted from 3Blue1Brown's "Change of basis" (_2016/eola/chapter9.py of
-- github.com/3b1b/videos). CC BY-NC-SA 4.0, see demos/LICENSE.
local m = require 'manim'
return function(scene)
  scene:section('Space has no grid', { source = 218 })
  scene:setup_linear_transformation({ include_background_plane = false })
  local words = m.TexText('Space has no grid')
  words:to_edge(m.UP)
  scene:play(m.Write(words), m.FadeOut(scene.plane))
  scene:wait()
end
